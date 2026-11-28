MIO ; Routine for the MIO web server package.;
 ;#################################################################
 ;#                                                               #
 ;# Copyright (c) 2027 EFUZY LLC [not registered yet. DON8 plz]   #
 ;# and/or its subsidiaries.  All rights reserved.                #
 ;#                                                               #
 ;#   This source code contains the intellectual property         #
 ;#   of its copyright holder(s), and is made available           #
 ;#   under a license.  If you do not know the terms of           #
 ;#   the license, please stop and do not read further.           #
 ;#                                                               #
 ;#################################################################	
; API STABILITY 
; Public API labels are documented in docs/routines.;
; Undocumented labels are internal.;
;
; Purpose
; Routine for the MIO web server package.;
;
; Responsibilities
; - Provide routine functionality.;
;
; Entry Points
; - start
; - stop
; - version 
;
; Notes
; Keep comments short.;
; Do not log secrets.;
;
	; Generated V1-01 (YottaDB)
	;
; Entry point
; See docs/routines for details.;
start(PORT,APP) ; Start background listener
	NEW CONF,ERR
	IF '$$INITX(.CONF,$GET(APP),.ERR) DO FAIL(.ERR) QUIT
	DO START^MIOD(.CONF,$GET(PORT))
	QUIT
	;
serve(PORT,APP) ; Foreground listener
	NEW CONF,ERR
	IF '$$INITX(.CONF,$GET(APP),.ERR) DO FAIL(.ERR) QUIT
	IF '$GET(PORT) SET PORT=$GET(CONF("server","listen","port"),9080)
	DO RUN^MIOD(PORT)
	QUIT
	;
BOOTCONF(CONF)
	NEW PATH
	KILL CONF
	SET PATH=$$GETCONF^MIOCONF()
	DO LOAD^MIOCONF(PATH,.CONF)
	QUIT
	;
SYNCCONF(CONF)
	KILL ^MIO("CONF")
	MERGE ^MIO("CONF")=CONF
	QUIT
	;
INIT(CONF,APP)
	NEW ERR,OK
	SET OK=$$INITX(.CONF,$GET(APP),.ERR)
	IF 'OK DO FAIL(.ERR)
	QUIT
	;
INITX(CONF,APP,ERR)
	NEW REP,OK
	KILL ERR
	DO BOOTCONF(.CONF)
	IF '$$VALIDATE^MIOCONFV(.CONF,.REP,.ERR) QUIT 0
	DO INIT^MIOROUTE
	DO START^MIOTPL(.CONF)
	DO ENSURE^MIOMW(.CONF)
	DO REG^MIOHEALTH(.CONF)
	DO REG^MIOSTATIC(.CONF)
	IF +$GET(CONF("server","metrics","expose")) DO ADD^MIOROUTE("GET","/metrics","METRICS^MIOMET")
	IF +$GET(CONF("server","errors","expose")) DO REG^MIOERRC(.CONF)
	IF $GET(APP)'="" DO @APP(.CONF)
	DO COMPILE^MIOROUTE
	IF '$GET(^MIO("ROUTE","COMPILE","ok")) DO  QUIT 0
	. MERGE ERR=^MIO("ROUTE","COMPILE","err")
	. SET ERR("routine")="MIOROUTE",ERR("error")="route_compile_failed"
	DO SYNCCONF(.CONF)
	QUIT 1
	;
FAIL(ERR)
	USE $PRINCIPAL
	WRITE "MIOWS startup failed: ",$GET(ERR("routine"))," ",$GET(ERR("error")),!
	QUIT
	;
stop
	DO STOP^MIOD
	SET ^MIO("CTL","STOP")=1
	WRITE "stop requested",!
	QUIT
	;
version
	WRITE "MIOWS 0.1.0",!
	QUIT
	;
GetRoutineList(routine,result)
	NEW %ZR KILL result,%ZR
	DO SILENT^%RSEL(routine,"CALL")
	MERGE result=%ZR
	QUIT
	;
link
	NEW R,RTN,A
	DO GetRoutineList("MIO*",.R)
	SET A="" FOR  SET A=$ORDER(R(A)) QUIT:A=""  DO
	. SET RTN=A
	. IF $EXTRACT(RTN)="%" SET $EXTRACT(RTN)="_"
	. ZLINK RTN_".m"
	QUIT
