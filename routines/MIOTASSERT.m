MIOTASSERT ; Full test suite assertions.
;
; NOTE
; Tests sometimes temporarily switch $IO to a read-only device (e.g. request fixture files).
; Assertions must ALWAYS print to $PRINCIPAL to avoid %YDB-E-DEVICEREADONLY.
;
OK(EXPR,MSG) ; Assert EXPR is truthy (1)
	IF +$GET(EXPR)=1 QUIT
	DO FAIL($GET(MSG,"assert failed"))
	QUIT
	;
EQ(A,B,MSG) ; Assert A equals B
	IF $GET(A)=$GET(B) QUIT
	DO FAIL($GET(MSG,"not equal")_": got="_$GET(A)_" expected="_$GET(B))
	QUIT
	;
NE(A,B,MSG) ; Assert A not equal B
	IF $GET(A)'=$GET(B) QUIT
	DO FAIL($GET(MSG,"unexpected equal")_": value="_$GET(A))
	QUIT
	;
HAS(REF,MSG) ; Assert $DATA(@REF)
	IF $DATA(@REF) QUIT
	DO FAIL($GET(MSG,"expected defined"))
	QUIT
	;
NOTHAS(REF,MSG) ; Assert '$DATA(@REF)
	IF '$DATA(@REF) QUIT
	DO FAIL($GET(MSG,"expected undefined"))
	QUIT
	;
FAIL(MSG) ; Print failure line
	; Force output to terminal to avoid read-only device errors.
	USE $PRINCIPAL
	WRITE "FAIL: ",$GET(MSG),!
	QUIT

	;
READWIRE(PATH,OUT) ; Test-only bounded response capture, retaining all CR/LF and binary bytes.
	NEW OIO,C
	SET OIO=$IO,OUT=""
	OPEN PATH:(readonly:stream:nowrap:chset="M")
	USE PATH
	FOR  READ *C QUIT:$ZEOF  SET OUT=OUT_$ZCHAR(C)
	CLOSE PATH
	USE OIO
	QUIT
	;
CLOSEWIRE(DEV) ; Avoid the sequential-file implicit newline on CLOSE.
	USE DEV SET $X=0
	CLOSE DEV
	USE $PRINCIPAL
	QUIT
	;
WIREHDR(OUT,KEY) ; Return exact field value from header section, never from payload.
	NEW P,H,I,LINE,PREFIX
	SET P=$ZFIND($GET(OUT),$CHAR(13,10,13,10))
	IF 'P QUIT ""
	SET H=$ZEXTRACT(OUT,1,P-5),PREFIX=KEY_": "
	FOR I=2:1:$LENGTH(H,$CHAR(13,10)) DO  QUIT:$GET(LINE)'=""
	. SET LINE=$PIECE(H,$CHAR(13,10),I)
	. IF $EXTRACT(LINE,1,$LENGTH(PREFIX))'=PREFIX SET LINE=""
	QUIT $EXTRACT($GET(LINE),$LENGTH(PREFIX)+1,$LENGTH($GET(LINE)))
	;
WIREBODY(OUT)
	NEW P SET P=$ZFIND($GET(OUT),$CHAR(13,10,13,10))
	IF 'P QUIT ""
	QUIT $ZEXTRACT(OUT,P,$ZLENGTH(OUT))
