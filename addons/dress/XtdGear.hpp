class XtdGearModels {
    class CfgWeapons {
        class STB73_dress_uniform {
            label = "[73] Dress Uniform";
            author = "73rd S-4 Team";
            options[] = {"grade", "cord"};
            class grade {
                label = "Jacket";
                values[] = {"Enlisted", "Officer", "Navy"};
                class Enlisted { label = "Enlisted"; };
                class Officer { label = "Officer"; };
                class Navy { label = "Navy"; };
            };
            class cord {
                label = "Cord";
                values[] = {"None", "Cord"};
                class None { label = "None"; };
                class Cord { label = "Cord"; };
            };
        };
    };
};
class XtdGearInfos {
    class CfgWeapons {
        class STB73_dress_enlisted {
            model = "STB73_dress_uniform";
            grade = "Enlisted";
            cord = "None";
        };
        class STB73_dress_enlisted_cord: STB73_dress_enlisted {
            cord = "Cord";
        };
        class STB73_dress_officer: STB73_dress_enlisted {
            grade = "Officer";
        };
        class STB73_dress_officer_cord: STB73_dress_officer {
            cord = "Cord";
        };
        class STB73_dress_navy: STB73_dress_enlisted {
            grade = "Navy";
        };
        class STB73_dress_navy_cord: STB73_dress_navy {
            cord = "Cord";
        };
    };
};
