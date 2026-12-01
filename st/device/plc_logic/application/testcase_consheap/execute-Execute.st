(* --- Interface --- *)
METHOD PROTECTED Execute : BOOL
VAR_OUTPUT
	iErrorCode : INT;
END_VAR
VAR
	xAssert               : BOOL;
	xAllRegistersReturned : BOOL;
	xInitialised          : BOOL;
	consHeap              : CANNY.ConsHeap;
	head                  : CANNY.CONS_REG;
	tail                  : CANNY.CONS_REG;
	second                : CANNY.CONS_REG;
	third                 : CANNY.CONS_REG;
	fourth                : CANNY.CONS_REG;
	fifth                 : CANNY.CONS_REG;
	emptyHead             : CANNY.CONS_REG;
	i                     : UINT;
	cell_adr              : POINTER TO CANNY.ConsCell;
END_VAR

(* --- Implementation --- *)
head    := consHeap.collect();
xAssert := TM.Assert_USint_Equal(THIS^, 1, head, "First allocation");
second  := consHeap.collect();
xAssert := TM.Assert_USint_Equal(THIS^, 2, second, "Second allocation");
third   := consHeap.collect();
xAssert := TM.Assert_USint_Equal(THIS^, 3, third, "Third allocation");
fourth  := consHeap.collect();
xAssert := TM.Assert_USint_Equal(THIS^, 4, fourth, "Fourth allocation");
fifth   := consHeap.collect();
xAssert := TM.Assert_USint_Equal(THIS^, 5, fifth, "Fifth allocation");
(* Keep the cell register: cons updates its VAR_IN_OUT list head. *)
tail    := second;
xAssert := TM.Assert_Bool_IsTrue(context     := THIS^,
	                             actualValue := consHeap.consp(head := head, cell_adr => cell_adr),
	                             wsErrorMsg  := "Allocated register should identify a cons cell");

xAssert := TM.Assert_Bool_IsTrue(context := THIS^, actualValue := cell_adr <> 0, wsErrorMsg := "Valid register should return a cell pointer");
xAssert := TM.Assert_Bool_IsFalse(context     := THIS^,
	                              actualValue := consHeap.consp(head := CANNY.CONS_NIL, cell_adr => cell_adr),
	                              wsErrorMsg  := "CONS_NIL is not a cons cell");

consHeap.rplaca(head := head, a := 16#55);
consHeap.rplacd(head := head, d := second);
xAssert := TM.Assert_USint_Equal(THIS^, 16#55, consHeap.car(head := head), "Read car");
xAssert := TM.Assert_USint_Equal(THIS^, second, consHeap.cdr(head := head), "Read cdr");
consHeap.cons(tail := tail, head := head);
xAssert := TM.Assert_USint_Equal(THIS^, head, tail, "Cons updates the list head");
xAssert := TM.Assert_USint_Equal(THIS^, 2, consHeap.cdr(head := head), "Cons links the previous head");

(* Append to an empty list replaces its head with the supplied tail. *)
emptyHead := CANNY.CONS_NIL;
consHeap.append(head := emptyHead, tail := fifth);
xAssert := TM.Assert_USint_Equal(THIS^, fifth, emptyHead, "Append initialises an empty list");

(* Append a chain to a non-empty list after its last cell. *)
consHeap.rplacd(head := third, d := fourth);
consHeap.append(head := head, tail := third);
xAssert := TM.Assert_USint_Equal(THIS^, second, consHeap.cdr(head := head), "Append preserves the existing prefix");
xAssert := TM.Assert_USint_Equal(THIS^, third, consHeap.cdr(head := second), "Append links the tail after the last cell");
xAssert := TM.Assert_USint_Equal(THIS^, fourth, consHeap.cdr(head := third), "Append preserves the supplied tail chain");
xAssert := TM.Assert_USint_Equal(THIS^, CANNY.CONS_NIL, consHeap.cdr(head := fourth), "Appended chain ends at CONS_NIL");

consHeap.rplaca(head := CANNY.CONS_NIL, a := 16#AA);
consHeap.rplacd(head := CANNY.CONS_NIL, d := 16#BB);
xAssert := TM.Assert_USint_Equal(THIS^, CANNY.CONS_NIL, consHeap.car(head := CANNY.CONS_NIL), "Invalid car read");
xAssert := TM.Assert_USint_Equal(THIS^, CANNY.CONS_NIL, consHeap.cdr(head := CANNY.CONS_NIL), "Invalid cdr read");
(* Return both cells, then free the first again while it is behind the free-list head. *)
consHeap.rplaca(head := second, a := 16#CC);
consHeap.garbage(head := CANNY.CONS_NIL);
consHeap.garbage(head := head);
xAssert := TM.Assert_USint_Equal(THIS^, CANNY.CONS_NIL, consHeap.car(head := head), "Garbage clears car");
xAssert := TM.Assert_USint_Equal(THIS^, 6, consHeap.cdr(head := head), "Garbage links to the free list");
consHeap.garbage(head := second);
xAssert := TM.Assert_USint_Equal(THIS^, CANNY.CONS_NIL, consHeap.car(head := second), "Garbage clears a second car");
xAssert := TM.Assert_USint_Equal(THIS^, head, consHeap.cdr(head := second), "Garbage prepends a cell");
consHeap.garbage(head := head);
xAssert := TM.Assert_USint_Equal(THIS^, head, consHeap.cdr(head := second), "Duplicate garbage is ignored");
head    := consHeap.collect();
xAssert := TM.Assert_USint_Equal(THIS^, second, head, "Collect returns the free-list head");
xAssert := TM.Assert_USint_Equal(THIS^, CANNY.CONS_NIL, consHeap.car(head := head), "Collect clears car");
xAssert := TM.Assert_USint_Equal(THIS^, CANNY.CONS_NIL, consHeap.cdr(head := head), "Collect clears cdr");
head    := consHeap.collect();
xAssert := TM.Assert_USint_Equal(THIS^, 1, head, "Collect returns the next free cell");
xAssert := TM.Assert_USint_Equal(THIS^, CANNY.CONS_NIL, consHeap.car(head := head), "Reused cell car is clear");
xAssert := TM.Assert_USint_Equal(THIS^, CANNY.CONS_NIL, consHeap.cdr(head := head), "Reused cell cdr is clear");
head    := consHeap.collect();
xAssert := TM.Assert_USint_Equal(THIS^, 6, head, "Collect preserves the remaining free list");
(* Reinitialise the heap so the exhaustion check starts with every register available. *)
xInitialised          := consHeap.FB_Init(bInitRetains := FALSE, bInCopyCode := FALSE);
xAssert               := TM.Assert_Bool_IsTrue(context := THIS^, actualValue := xInitialised, wsErrorMsg := "FB_Init should succeed");

(* Drain the full heap and verify that each register is returned once in order. *)
xAllRegistersReturned := TRUE;
FOR i := 1 TO CANNY.CONS_MAX DO
	head := consHeap.collect();

	IF head <> TO_USINT(i) THEN
		xAllRegistersReturned := FALSE;
	END_IF
END_FOR

xAssert :=
	TM.Assert_Bool_IsTrue(context := THIS^, actualValue := xAllRegistersReturned, wsErrorMsg := "Collect should return each register exactly once in order");

xAssert := TM.Assert_Bool_IsTrue(context     := THIS^,
	                             actualValue := consHeap.consp(head := CANNY.CONS_MAX, cell_adr => cell_adr),
	                             wsErrorMsg  := "The maximum register should be valid");

xAssert := TM.Assert_Bool_IsTrue(context := THIS^, actualValue := cell_adr <> 0, wsErrorMsg := "The maximum register should return a cell pointer");
head    := consHeap.collect();
xAssert := TM.Assert_USint_Equal(THIS^, CANNY.CONS_NIL, head, "Collect returns CONS_NIL when exhausted");
Execute := TRUE;
