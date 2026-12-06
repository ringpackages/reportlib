# Expression functions : Ring standard names (char number fabs substr copy ...)
# Run from this folder :  ring test_functions.ring
load "guilib.ring"
load "../reportlib/reportlib.ring"

nFail = 0
oParser = makeParser()

check("char", ev('char(65)'), "A")
check("ascii", ev('ascii("A")'), 65)
check("number", ev('number("12") + 1'), 13)
check("string", ev('string(5) & "x"'), "5x")
check("fabs", ev('fabs(0 - 3.5)'), 3.5)
check("substr part", ev('substr("abcdef", 2, 3)'), "bcd")
check("substr tail", ev('substr("abcdef", 4)'), "def")
check("substr pos", ev('substr("abcdef", "cd")'), 3)
check("substr replace", ev('substr("a-b-c", "-", "+")'), "a+b+c")
check("copy", ev('copy("ab", 3)'), "ababab")
check("reverse", ev('reverse("abc")'), "cba")
check("pow", ev('pow(2, 10)'), 1024)
check("diffdays", ev('diffdays("10/01/2024", "01/01/2024")'), 9)
check("isnumber", ev('isnumber(5)'), 1)
check("arabicdigits", ev('arabicdigits("1,234.5")'), char(217)+char(161)+char(217)+char(172)+char(217)+char(162)+char(217)+char(163)+char(217)+char(164)+char(217)+char(171)+char(217)+char(165))
check("old name", left(ev('chr(65)'), 8), "#Error: ")
check("old name2", left(ev('abs(1)'), 8), "#Error: ")

if nFail = 0 { ? "Failures: 0" else ? "Failures: " + nFail }

func makeParser
	oAggs = new ReportAggregates
	oAggsKeep = ref(oAggs)
	return new ReportExprParser(oAggs)

func ev cExpr
	aNode = oParser.parse(cExpr, C_SCOPE_REPORT, 0)
	return rptEval(aNode, NULL)

func check cName, got, expected
	if got != expected {
		nFail++
		? "FAIL " + cName + " : got [" + got + "] expected [" + expected + "]"
	}
