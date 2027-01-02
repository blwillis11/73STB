// The dropdown "GALAHAD's face" in a screen's attributes. Before the include, GALAHAD_PICTURE(FACE) gives the path of a picture.
// His screen is hidden selection 0.
class Attributes
{
	class STB73_GalahadFace
	{
		displayName = "GALAHAD's face";
		tooltip = "How GALAHAD looks on this screen.";
		property = "STB73_GalahadFace";
		control = "Combo";
		typeName = "STRING";
		defaultValue = "''";
		expression = "_this setObjectTextureGlobal [0, [_value, getArray (configOf _this >> 'hiddenSelectionsTextures') select 0] select (_value == '')]";
		class Values
		{
			class Page { name = "Page (calm)"; value = ""; };
			class Happy { name = "Happy"; value = GALAHAD_PICTURE(happy); };
			class Wink { name = "Wink"; value = GALAHAD_PICTURE(wink); };
			class Angry { name = "Angry"; value = GALAHAD_PICTURE(angry); };
			class Sleepy { name = "Sleepy"; value = GALAHAD_PICTURE(sleepy); };
			class Love { name = "Love"; value = GALAHAD_PICTURE(love); };
		};
	};
};
