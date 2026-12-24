// Jacketed hollow point: expands on impact, more effect on soft targets, stopped by armour and cover
// Same case and bullet weight as the Ball round, only the values below are different

#define TOTAL_MASS				24.6 // grams

#define PROJ_MASS				120 // grain
#define PROJ_LENGTH				49.0 // mm

#define PROJ_DRAG				-0.00072
#define PROJ_DRAG_COEF			0.147

#define PROJ_DEFLECT_ANGLE		35 // degrees
#define PROJ_PEN_DEPTH			4.5 // mm (Ball: 10)
#define HIT_FACTOR				1.25 // damage compared to Ball

#define DEFAULT_VELOCITY		975 // m/s
