class CfgAmmo
{
	class STB73_B_68x51_Ball;
	class STB73_B_68x51_JHP: STB73_B_68x51_Ball
	{
		hit = __EVAL(DAMAGE * HIT_FACTOR);
		caliber = __EVAL(CALIBER);
		deflecting = PROJ_DEFLECT_ANGLE;
		airFriction = PROJ_DRAG;

		ACE_bulletLength = PROJ_LENGTH;
		ACE_ballisticCoefficients[] = {PROJ_DRAG_COEF};
	};
};
