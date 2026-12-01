(* --- Interface --- *)
METHOD PROTECTED Execute : BOOL
VAR_OUTPUT
	iErrorCode : INT;
END_VAR
VAR
	fbTalkBack   : CANNY.Talkback_REAL;
	xAllAccepted : BOOL;
	xAssert      : BOOL;
	i            : UINT;
END_VAR

(* --- Implementation --- *)
IF NOT TM.Assert_UDInt_Equal(context := THIS^, 0, fbTalkBack.usageLimit, wsErrorMsg := "Default usage limit") THEN
	RETURN;
END_IF

IF NOT TM.Assert_Bool_IsTrue(context := THIS^, actualValue := fbTalkBack.Acc(1.0), wsErrorMsg := "Accept first sample") THEN
	RETURN;
END_IF

(* EN gates capping without preventing samples from being accumulated. *)
fbTalkBack(EN := FALSE, usageLimit := 0);

IF NOT TM.Assert_Bool_IsFalse(context := THIS^, actualValue := fbTalkBack.ENO, wsErrorMsg := "Disabled talkback does not cap") THEN
	RETURN;
END_IF

IF NOT TM.Assert_UDInt_Equal(context := THIS^, 0, fbTalkBack.usageLimit, wsErrorMsg := "Disabled talkback retains zero limit") THEN
	RETURN;
END_IF

fbTalkBack(EN := TRUE, usageLimit := 0);

IF NOT TM.Assert_Bool_IsTrue(context := THIS^, actualValue := fbTalkBack.ENO, wsErrorMsg := "Zero limit caps pending samples") THEN
	RETURN;
END_IF

fbTalkBack(EN := TRUE, usageLimit := 0);

IF NOT TM.Assert_Bool_IsFalse(context := THIS^, actualValue := fbTalkBack.ENO, wsErrorMsg := "Zero limit does not cap an empty buffer") THEN
	RETURN;
END_IF

IF NOT TM.Assert_UDInt_Equal(context := THIS^, 0, fbTalkBack.usageLimit, wsErrorMsg := "Zero limit is retained") THEN
	RETURN;
END_IF

(* A buffer at its limit is unchanged; lowering the limit caps it once. *)
xAssert := TM.Assert_Bool_IsTrue(context := THIS^, actualValue := fbTalkBack.Acc(2.0), wsErrorMsg := "Accept second sample");

IF NOT xAssert THEN
	RETURN;
END_IF

xAssert := TM.Assert_Bool_IsTrue(context := THIS^, actualValue := fbTalkBack.Acc(3.0), wsErrorMsg := "Accept third sample");

IF NOT xAssert THEN
	RETURN;
END_IF

fbTalkBack(EN := TRUE, usageLimit := 2);

IF NOT TM.Assert_Bool_IsFalse(context := THIS^, actualValue := fbTalkBack.ENO, wsErrorMsg := "Samples at the limit are retained") THEN
	RETURN;
END_IF

IF NOT TM.Assert_UDInt_Equal(context := THIS^, 2, fbTalkBack.usageLimit, wsErrorMsg := "Two-sample limit is retained") THEN
	RETURN;
END_IF

xAssert := TM.Assert_Bool_IsTrue(context := THIS^, actualValue := fbTalkBack.Acc(4.0), wsErrorMsg := "Accept sample beyond the limit");

IF NOT xAssert THEN
	RETURN;
END_IF

fbTalkBack(EN := TRUE, usageLimit := 2);

IF NOT TM.Assert_Bool_IsTrue(context := THIS^, actualValue := fbTalkBack.ENO, wsErrorMsg := "Excess samples are capped") THEN
	RETURN;
END_IF

fbTalkBack(EN := TRUE, usageLimit := 2);

IF NOT TM.Assert_Bool_IsFalse(context := THIS^, actualValue := fbTalkBack.ENO, wsErrorMsg := "Capping to the limit happens once") THEN
	RETURN;
END_IF

fbTalkBack(EN := TRUE, usageLimit := 1);

IF NOT TM.Assert_Bool_IsTrue(context := THIS^, actualValue := fbTalkBack.ENO, wsErrorMsg := "Reducing the limit caps again") THEN
	RETURN;
END_IF

IF NOT TM.Assert_UDInt_Equal(context := THIS^, 1, fbTalkBack.usageLimit, wsErrorMsg := "Reduced limit is retained") THEN
	RETURN;
END_IF

fbTalkBack(EN := TRUE, usageLimit := 1);

IF NOT TM.Assert_Bool_IsFalse(context := THIS^, actualValue := fbTalkBack.ENO, wsErrorMsg := "Reduced limit is stable") THEN
	RETURN;
END_IF

(* The fixed-size backing buffer accepts new samples by capping its oldest entry. *)
xAllAccepted := TRUE;

FOR i := 1 TO 130 DO
	IF NOT fbTalkBack.Acc(UINT_TO_REAL(i)) THEN
		xAllAccepted := FALSE;
	END_IF
END_FOR

IF NOT TM.Assert_Bool_IsTrue(context := THIS^, actualValue := xAllAccepted, wsErrorMsg := "Accept samples beyond buffer capacity") THEN
	RETURN;
END_IF

fbTalkBack(EN := TRUE, usageLimit := 128);

IF NOT TM.Assert_Bool_IsFalse(context := THIS^, actualValue := fbTalkBack.ENO, wsErrorMsg := "Capacity auto-capping leaves 128 samples") THEN
	RETURN;
END_IF

IF NOT TM.Assert_UDInt_Equal(context := THIS^, 128, fbTalkBack.usageLimit, wsErrorMsg := "Capacity limit is reported") THEN
	RETURN;
END_IF

fbTalkBack(EN := TRUE, usageLimit := 127);

IF NOT TM.Assert_Bool_IsTrue(context := THIS^, actualValue := fbTalkBack.ENO, wsErrorMsg := "Lowering the limit below capacity caps") THEN
	RETURN;
END_IF

fbTalkBack(EN := TRUE, usageLimit := 127);

IF NOT TM.Assert_Bool_IsFalse(context := THIS^, actualValue := fbTalkBack.ENO, wsErrorMsg := "Capacity remains at the reduced limit") THEN
	RETURN;
END_IF

IF NOT TM.Assert_UDInt_Equal(context := THIS^, 127, fbTalkBack.usageLimit, wsErrorMsg := "Reduced capacity limit is retained") THEN
	RETURN;
END_IF

Execute := TRUE;
