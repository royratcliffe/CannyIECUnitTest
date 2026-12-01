(* --- Interface --- *)
{attribute 'test'}
{attribute 'testcasename':='TalkBack_REAL'}
{attribute 'testcasetimeout':='15000'}
FUNCTION_BLOCK TestCase_TalkBack_REAL EXTENDS Testcase
VAR_INPUT
END_VAR
VAR_OUTPUT
	fbTalkBack   : CANNY.TalkBack_REAL;
END_VAR
VAR
END_VAR

(* --- Implementation --- *)
SUPER^();
