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
	; The application entry point. Configure and register routes here.
	DO start("")
	QUIT
	;
start(PORT,APP) ; Start background listener
	NEW CONF,ERR
	IF '$$INITX(.CONF,$GET(APP),.ERR,$GET(PORT)) DO FAIL(.ERR) QUIT
	DO START^MIOD(.CONF,CONF("server","listen","port"))
	QUIT
	;
serve(PORT,APP) ; Foreground listener
	NEW CONF,ERR
	IF '$$INITX(.CONF,$GET(APP),.ERR,$GET(PORT)) DO FAIL(.ERR) QUIT
	DO RUN^MIOD(CONF("server","listen","port"))
	QUIT
	;
BOOTCONF(CONF) ; Native M configuration. Edit these defaults for your application.
	KILL CONF
	; Server and request limits
	SET CONF("server","name")="miows"
	SET CONF("server","version")="0.1.0"
	SET CONF("server","environment")="dev"
	SET CONF("server","listen","port")=9080
	SET CONF("server","process","gracefulShutdownSeconds")=3
	SET CONF("server","keepAlive","enabled")=1
	SET CONF("server","keepAlive","maxRequests")=100
	SET CONF("server","keepAlive","idleSeconds")=10
	; The inherited read timeout keys are in seconds despite their names.
	SET CONF("server","timeouts","readHeaderMs")=2
	SET CONF("server","timeouts","readBodyMs")=3
	SET CONF("server","timeouts","writeResponseMs")=30000
	SET CONF("server","limits","maxRequestLineBytes")=8192
	SET CONF("server","limits","maxHeaderCount")=80
	SET CONF("server","limits","maxHeaderBytes")=65536
	SET CONF("server","limits","maxBodyBytes")=10485760
	; Templates and static files
	SET CONF("server","templateDir")="templates"
	SET CONF("templates","root")="templates/"
	SET CONF("templates","ext")=".html"
	SET CONF("templates","precompileEnabled")=0
	SET CONF("templates","devWatchEnabled")=0
	SET CONF("server","static","enabled")=0
	SET CONF("server","static","mount")="/public"
	SET CONF("server","static","root")="public"
	SET CONF("server","static","dirListing","enabled")=0
	; Security and operational controls
	SET CONF("server","security","preset")="balanced"
	SET CONF("server","log","access","enabled")=1
	SET CONF("server","log","access","format")="json"
	SET CONF("server","metrics","enabled")=1
	SET CONF("server","metrics","expose")=0
	SET CONF("server","errors","enabled")=0
	SET CONF("server","errors","expose")=0
	SET CONF("server","rate","enabled")=1
	SET CONF("server","rate","rps")=20
	SET CONF("server","rate","burst")=40
	SET CONF("server","rate","trustProxy")=0
	SET CONF("metrics","enabled")=0
	; Authentication: supply secrets outside source control.
	SET CONF("auth","enabled")=1
	SET CONF("auth","mode")="api_key"
	SET CONF("auth","protectMode")="prefix"
	SET CONF("auth","apiKey","header")="X-Api-Key"
	SET CONF("auth","apiKey","value")=$ZTRNLNM("MIO_API_KEY")
	SET CONF("auth","protect","prefix",1)="/api/"
	SET CONF("auth","protect","prefix",2)="/admin/"
	SET CONF("auth","protect","prefix",3)="/debug/"
	SET CONF("auth","protect","prefix",4)="/metrics"
	SET CONF("websocket","idleTimeoutSeconds")=900
	SET CONF("websocket","maxFrameBytes")=262144
	SET CONF("websocket","maxMessageBytes")=1048576
	QUIT
	;
REG(CONF) ; Register your application routes here.
	DO REG^MIOHEALTH(.CONF)
	DO ADD^MIOROUTE("GET","/api/ping","PING^MIOROUTE")
	DO ADD^MIOROUTE("GET","/","HOME^MIO")
	; Optional server features
	DO REG^MIOSTATIC(.CONF)
	IF +$GET(CONF("server","metrics","expose")) DO ADD^MIOROUTE("GET","/metrics","METRICS^MIOMET")
	IF +$GET(CONF("server","errors","expose")) DO REG^MIOERRC(.CONF)
	; Uncomment to enable the WebSocket echo example:
	; DO ADDWS^MIOROUTE("/ws","WSECHO^MIOWS")
	; Add your own handlers, for example:
	; DO ADD^MIOROUTE("GET","/customers/:id","SHOW^MYAPP")
	QUIT
	;
HOME(DEV,CONF,REQ,CTX) ; Minimal application handler
	NEW HEAD,BODY
	SET HEAD("Content-Type")="text/plain; charset=utf-8"
	SET BODY="Hello from MIOWS"
	DO RESP^MIOHTTP(.DEV,.CONF,200,.HEAD,BODY,$GET(CTX("request_id")))
	SET CTX("status")=200
	QUIT
	;
SYNCCONF(CONF) ; Publish runtime configuration to connection jobs.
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
INITX(CONF,APP,ERR,PORT) ; Initialize without opening a socket.
	NEW REP
	KILL ERR
	DO BOOTCONF(.CONF)
	IF $GET(PORT)'="" SET CONF("server","listen","port")=PORT
	IF '$$VALIDATE^MIOCONFV(.CONF,.REP,.ERR) QUIT 0
	DO INIT^MIOROUTE(1)
	DO START^MIOTPL(.CONF)
	DO ENSURE^MIOMW(.CONF)
	DO REG(.CONF)
	; Optional trusted legacy application hook; ordinary apps use REG above.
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
