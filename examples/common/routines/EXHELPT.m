EXHELPT ; Shared storage and input safety tests.
	NEW ROOT,ERR,ID,OBJ,OK,REQ,CONF
	SET ROOT=$NA(^TMP($J,"EXHELPTEST"))
	KILL @ROOT
	SET ID=$$SAVE^EXHELP(ROOT,"","Alpha","First",.ERR)
	DO EQ^MIOTASSERT(ID,1,"create")
	SET OK=$$READ^EXHELP(ROOT,ID,.OBJ)
	DO EQ^MIOTASSERT(OK,1,"read")
	DO EQ^MIOTASSERT($GET(OBJ("name")),"Alpha","stored name")
	SET OK=$$SAVE^EXHELP(ROOT,ID,"Beta","Second",.ERR)
	DO EQ^MIOTASSERT(OK,ID,"update")
	DO LIST^EXHELP(ROOT,"bet",.OBJ)
	DO EQ^MIOTASSERT($GET(OBJ("count")),1,"search")
	SET OK=$$SAVE^EXHELP(ROOT,"","$$danger","",.ERR)
	DO EQ^MIOTASSERT(OK,0,"reject callable value")
	SET OK=$$REMOVE^EXHELP(ROOT,ID,.ERR)
	DO EQ^MIOTASSERT(OK,1,"delete")
	SET OK=$$READ^EXHELP(ROOT,ID,.OBJ)
	DO EQ^MIOTASSERT(OK,0,"deleted record")
	SET @ROOT@("next")=100
	SET OK=$$SAVE^EXHELP(ROOT,"","More","",.ERR)
	DO EQ^MIOTASSERT($GET(ERR("error")),"demo_limit","bounded demo")
	KILL @ROOT
	DO BOOTCONF^MIO(.CONF)
	SET REQ("hdr","content-type")="application/x-www-form-urlencoded"
	DO BODYINIT^MIOHTTP(.REQ,.CONF,19)
	DO BODYAPPEND^MIOHTTP(.REQ,.CONF,"name=One&value=Two",.ERR)
	SET OK=$$FORM^EXHELP(.REQ,.OBJ,.ERR)
	DO EQ^MIOTASSERT(OK,1,"valid form")
	DO EQ^MIOTASSERT($GET(OBJ("name")),"One","form value")
	DO BODYINIT^MIOHTTP(.REQ,.CONF,15)
	DO BODYAPPEND^MIOHTTP(.REQ,.CONF,"name=A&name=B",.ERR)
	SET OK=$$FORM^EXHELP(.REQ,.OBJ,.ERR)
	DO EQ^MIOTASSERT(OK,0,"duplicate field rejected")
	DO BODYFREE^MIOHTTP(.REQ)
	QUIT
