"""Adds the thruster flames to the FV-37 Jackdaw (VT37X) models and their model.cfg.

Run it again after exporting a model from Blender, as the flames are not in the Blender files:
    python tools/add_engine_flames.py
A file that already has flames is left alone. Needs nothing but Python.

Each engine gets a short banded flame in the eight-sided shape of its nozzle and a glow at the opening.
They hang on the engine bone, so they tilt with it.
The fixed nozzle at the end of the hull (number 5) burns in forward flight only.
model.cfg slides the middle and the tip back with the throttle, makes them flicker, and hides all of it with the engine off.
"""
import math
import re
import struct
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1] / "addons" / "vehicles" / "data" / "VT37X"
MODELS = ["VT37X.p3d", "CAS/VT37X_CAS.p3d", "EW/VT37X_EW.p3d", "CAP/VT37X_CAP.p3d"]
TEXTURE = r"z\73STB\addons\vehicles\data\VT37X\tex\vt37x_flame_ca.paa"
MATERIAL = r"z\73STB\addons\vehicles\data\VT37X\vt37x_flame.rvmat"

# x, y, z of the nozzle opening (z points to the tail), resting length, and one corner pair of the opening: the rest mirrors it.
# The corners sit about 1 cm inside the metal, so no lit corner shows past it at night.
ENGINES = {1: (2.17, -0.1, 8.38, 0.6, (0.186, 0.282), (0.248, 0.207)), 2: (-2.17, -0.1, 8.38, 0.6, (0.186, 0.282), (0.248, 0.207)),
           3: (6.95, -0.6, 5.52, 0.4, (0.103, 0.173), (0.137, 0.129)), 4: (-6.95, -0.6, 5.52, 0.4, (0.103, 0.173), (0.137, 0.129)),
           5: (0.0, 0.396, 6.84, 0.55, (0.215, 0.185), (0.284, 0.095))}
FIXED = {5}  # hangs on the hull instead of an engine, and goes out as the engines tilt for hover
MID, TIP = 0.2, 0.5  # metres the middle and the tip move back at full throttle
LAST_LOD = 1100  # visual LODs only: the shadow, geometry and memory LODs come after


def flame(engine):
    """Points, faces and the selection of each point for one engine."""
    x, y, z, length, (ax, ay), (bx, by) = ENGINES[engine]
    corners = [(ax, ay), (bx, by), (bx, -by), (ax, -ay), (-ax, -ay), (-bx, -by), (-bx, by), (-ax, ay)]
    points, faces, bones = [], [], []

    def quad(new_points, uvs, normal, names):
        start = len(points)
        points.extend(new_points)
        bones.extend(names)
        for order in ((0, 1, 2), (0, 2, 3), (0, 2, 1), (0, 3, 2)):  # both sides
            faces.append([(start + i, normal, *uvs[i]) for i in order])

    rings = ((-0.02, 0.97, "base", 0.01), (0.45, 0.87, "mid", 0.45), (1.0, 0.44, "tip", 0.99))
    for (near, wide_a, bone_a, u_a), (far, wide_b, bone_b, u_b) in zip(rings, rings[1:]):
        za, zb = z + near * length, z + far * length
        for (px, py), (qx, qy) in zip(corners, corners[1:] + corners[:1]):
            normal = (py - qy, qx - px, 0.0)
            scale = math.hypot(*normal)
            quad([(x + px * wide_a, y + py * wide_a, za), (x + qx * wide_a, y + qy * wide_a, za),
                  (x + qx * wide_b, y + qy * wide_b, zb), (x + px * wide_b, y + py * wide_b, zb)],
                 [(u_a, 0.01), (u_a, 0.73), (u_b, 0.73), (u_b, 0.01)],
                 tuple(-n / scale for n in normal), [bone_a, bone_a, bone_b, bone_b])
    for i in (0, 2, 4):  # the glow that fills the opening
        ring = [corners[0], corners[i + 1], corners[i + 2], corners[(i + 3) % 8]]
        quad([(x + px * 0.97, y + py * 0.97, z + 0.01) for px, py in ring],
             [(0.125 + 0.11 * px / bx, 0.875 + 0.11 * py / ay) for px, py in ring], (0.0, 0.0, 1.0), ["base"] * 4)
    return points, faces, [f"flame_{engine}_{b}" for b in bones]


def text_end(data, pos):
    return data.index(b"\0", pos) + 1


def edit_lod(data, pos, add):
    """Returns the LOD at pos, with flames if asked for, and where the next one starts."""
    start = pos
    n_points, n_normals, n_faces = struct.unpack_from("<3I", data, pos + 12)
    points_at = pos + 28
    normals_at = points_at + n_points * 16
    faces_at = normals_at + n_normals * 12
    pos = faces_at
    for _ in range(n_faces):
        pos = text_end(data, text_end(data, pos + 72))
    faces_end = pos
    if data[pos:pos + 4] != b"TAGG":
        raise ValueError("not a LOD this tool can read")
    pos += 4
    tags = []
    while True:
        name_end = text_end(data, pos + 1)
        name = data[pos + 1:name_end - 1]
        size = struct.unpack_from("<I", data, name_end)[0]
        tags.append((data[pos:name_end], name, data[name_end + 4:name_end + 4 + size]))
        pos = name_end + 4 + size
        if name == b"#EndOfFile#":
            break
    resolution = struct.unpack_from("<f", data, pos)[0]
    pos += 4
    if not add or resolution > LAST_LOD:
        return data[start:pos], pos

    points, normals, faces, uvs, selections = b"", b"", b"", b"", {}
    count_points = count_normals = count_faces = 0
    for engine in ENGINES:
        new_points, new_faces, bones = flame(engine)
        for p, bone in zip(new_points, bones):
            selections.setdefault(bone, (set(), set()))[0].add(len(points) // 16)
            points += struct.pack("<3fI", *p, 0)
        for face in new_faces:
            body = b""
            for i, normal, u, v in face:
                body += struct.pack("<IIff", n_points + count_points + i, n_normals + count_normals, u, v)
                uvs += struct.pack("<ff", u, v)
            normals += struct.pack("<3f", *face[0][1])
            count_normals += 1
            faces += struct.pack("<I", 3) + body + bytes(16) + struct.pack("<I", 0) + TEXTURE.encode() + b"\0" + MATERIAL.encode() + b"\0"
            for bone in {bones[i] for i, *_ in face}:
                selections[bone][1].add(count_faces)
            count_faces += 1
        count_points += len(new_points)

    out = bytearray(data[start:start + 28])
    struct.pack_into("<3I", out, 12, n_points + count_points, n_normals + count_normals, n_faces + count_faces)
    out += data[points_at:normals_at] + points + data[normals_at:faces_at] + normals + data[faces_at:faces_end] + faces + b"TAGG"

    def tag(head, body):
        return head + struct.pack("<I", len(body)) + body

    for head, name, body in tags:
        if name == b"#EndOfFile#":
            for bone, (in_points, in_faces) in selections.items():
                flags = bytes(n_points) + bytes(int(i in in_points) for i in range(count_points))
                flags += bytes(n_faces) + bytes(int(i in in_faces) for i in range(count_faces))
                out += tag(b"\1" + bone.encode() + b"\0", flags)
        elif name == b"#UVSet#":
            body += uvs
        elif not name.startswith(b"#"):
            body = body[:n_points] + bytes(count_points) + body[n_points:] + bytes(count_faces)
        elif name != b"#Property#":
            raise ValueError(f"unknown tag {name}")
        out += tag(head, body)
    out += struct.pack("<f", resolution)
    return bytes(out), pos


def edit_model(path, add=True):
    data = path.read_bytes()
    if data[:4] != b"MLOD":
        raise ValueError(f"{path} is not an editable model")
    if add and b"flame_1_tip\0" in data:
        print(f"{path.name}: already has flames")
        return None
    lods = struct.unpack_from("<I", data, 8)[0]
    out, pos = [data[:12]], 12
    for _ in range(lods):
        lod, pos = edit_lod(data, pos, add)
        out.append(lod)
    out.append(data[pos:])
    return b"".join(out)


def animations():
    text = ""

    def block(name, **values):
        nonlocal text
        text += f"\t\t\tclass {name}\n\t\t\t{{\n"
        for key, value in values.items():
            text += f'\t\t\t\t{key}="{value}";\n' if isinstance(value, str) else f"\t\t\t\t{key}={value};\n"
        text += "\t\t\t};\n"

    for e in ENGINES:
        axis = 1 if e in FIXED else e  # the fixed nozzle has no points of its own, but points the same way
        for part in ("base", "mid", "tip"):
            block(f"flame_{e}_{part}_hide", type="hide", source="rpm", selection=f"flame_{e}_{part}", sourceAddress="clamp",
                  minValue=0, maxValue=1, hideValue=0, unHideValue=0.2)
        if e in FIXED:
            for part, back in (("base", 0), ("mid", 0.2), ("tip", 0.45)):
                block(f"flame_{e}_{part}_hover_hide", type="hide", source="thrustVector", selection=f"flame_{e}_{part}", sourceAddress="clamp",
                      minValue=0, maxValue=1, hideValue=0.35)
                block(f"flame_{e}_{part}_brake_hide", type="hide", source="Brake_tilt_source", selection=f"flame_{e}_{part}", sourceAddress="clamp",
                      minValue=0, maxValue=1, hideValue=0.05)  # it cannot turn round to brake
                if back:  # grows out of the nozzle instead of popping up
                    block(f"flame_{e}_{part}_hover_shrink", type="translation", source="thrustVector", selection=f"flame_{e}_{part}",
                          begin=f"Exhaust_{axis}_pos", end=f"Exhaust_{axis}_dir", memory=1, sourceAddress="clamp",
                          minValue=0.05, maxValue=0.35, offset0=0, offset1=-back)
        for part, move in (("mid", MID), ("tip", TIP)):
            block(f"flame_{e}_{part}_throttle", type="translation", source="throttle", selection=f"flame_{e}_{part}",
                  begin=f"Exhaust_{axis}_pos", end=f"Exhaust_{axis}_dir", memory=1, sourceAddress="clamp",
                  minValue=0.1, maxValue=1, offset0=0, offset1=move)
        # two uneven beats, different on every engine, so the flicker does not look like a pulse
        for n, (period, size) in enumerate(((0.043 + 0.004 * e, 0.05), (0.121 + 0.011 * e, 0.04))):
            block(f"flame_{e}_tip_flicker_{n}", type="translation", source="time", selection=f"flame_{e}_tip",
                  begin=f"Exhaust_{axis}_pos", end=f"Exhaust_{axis}_dir", memory=1, sourceAddress="mirror",
                  minValue=0, maxValue=round(period, 3), offset0=-size, offset1=size)
    return text


def edit_config(path):
    text = path.read_bytes().decode("utf-8")
    if "flame_1_tip" in text:
        print(f"{path.parent.name}/{path.name}: already has flames")
        return None
    newline = "\r\n" if "\r\n" in text else "\n"
    text = text.replace("\r\n", "\n")
    bones = "".join(f'\t\t\t"flame_{e}_{p}","{"" if e in FIXED else f"engine_{e}"}",\n' for e in ENGINES for p in ("base", "mid", "tip"))
    text, a = re.subn(r'(\t*"glow_engine_4","engine_4",\n)', lambda m: m[1] + bones, text)
    text, b = re.subn(r"(\t*class glow_engine_1_hide\n)", lambda m: animations() + m[1], text)
    if (a, b) != (1, 1):
        raise ValueError(f"{path}: found {a} bone lists and {b} glow animations, expected one of each")
    return text.replace("\n", newline).encode("utf-8")


if __name__ == "__main__":
    for model in MODELS:
        file = ROOT / model
        for target, new in ((file, edit_model(file)), (file.with_name("model.cfg"), edit_config(file.with_name("model.cfg")))):
            if new:
                target.write_bytes(new)
                print(f"{target.parent.name}/{target.name}: flames added")
