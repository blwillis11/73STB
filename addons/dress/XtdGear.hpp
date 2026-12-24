class XtdGearModels {
    class CfgWeapons {
        class STB73_dress_uniform {
            label = "[73] Dress Uniform";
            author = "73rd S-4 Team";
            options[] = {"grade", "cord"};
            class grade {
                label = "Grade";
                values[] = {"Enlisted", "Officer"};
                class Enlisted { label = "Enlisted"; };
                class Officer { label = "Officer"; };
            };
            class cord {
                label = "Cord";
                values[] = {"None", "Cord"};
                class None { label = "None"; };
                class Cord { label = "Cord"; };
            };
        };
        class STB73_dress_uniform_navy {
            label = "[73] Dress Uniform (Navy)";
            author = "73rd S-4 Team";
            options[] = {"trousers", "cord"};
            class trousers {
                label = "Trousers";
                values[] = {"Grey", "White", "Blue"};
                class Grey { label = "Grey"; };
                class White { label = "White"; };
                class Blue { label = "Blue"; };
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
        class STB73_dress_navy {
            model = "STB73_dress_uniform_navy";
            trousers = "Grey";
            cord = "None";
        };
        class STB73_dress_navy_cord: STB73_dress_navy {
            cord = "Cord";
        };
        class STB73_dress_navy_white: STB73_dress_navy {
            trousers = "White";
        };
        class STB73_dress_navy_white_cord: STB73_dress_navy_white {
            cord = "Cord";
        };
        class STB73_dress_navy_blue: STB73_dress_navy {
            trousers = "Blue";
        };
        class STB73_dress_navy_blue_cord: STB73_dress_navy_blue {
            cord = "Cord";
        };
    };
};
