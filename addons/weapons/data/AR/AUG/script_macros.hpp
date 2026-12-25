/*

	Values for ballistic calculations

	https://docs.google.com/spreadsheets/d/1hOKHnu5aZtMZNODdSnWgqW1xurxrQLIX8XI_FlokJKY/edit?usp=sharing

*/

#include "\z\73STB\addons\weapons\data\ammo\68x51\Ball\script_macros.hpp"

#define ROF					750 // Rounds per minute
#define ACCURACY			0.025 // Degrees
#define MOA(x) ((x) * (pi / (60 * 180))) // minutes of angle to radians

#define BARREL_LENGTH		508 // mm
#define BARREL_TWIST		177.8 // mm

#define MUZZLE_VELOCITY		914 // m/s

#define WEIGHT				7.2 // Pounds