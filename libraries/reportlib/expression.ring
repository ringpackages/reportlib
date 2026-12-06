/*
**	Project : Ring Report Designer
**	File    : libraries/reportlib/expression.ring
**	Purpose : Expression language used by report elements
**
**	Expressions are used inside {...} placeholders of text elements, and in the
**	"visible" / "source" / "filter" properties.  They are parsed to a small AST
**	(once, when the report starts) and evaluated for every record.
**
**	Syntax
**		Numbers 12 3.5      Strings "text" 'text'      true false null
**		Fields  name  [Unit Price]  master.id          (see ReportContext)
**		Params  @title      System variables  #page #pages #row #date #time
**		Operators  + - * / % ^   &(concat)   = != < <= > >=   and or not
**		Functions  sum() count() avg() min() max()   (aggregates)
**			   iif() upper() lower() left() right() substr() len() round() format() ...
*/

# AST node types
	C_N_NUM   = 1	# [ C_N_NUM  , value ]
	C_N_STR   = 2	# [ C_N_STR  , value ]
	C_N_FIELD = 3	# [ C_N_FIELD, name ]
	C_N_PARAM = 4	# [ C_N_PARAM, name ]
	C_N_SYS   = 5	# [ C_N_SYS  , name ]
	C_N_NEG   = 6	# [ C_N_NEG  , node ]
	C_N_NOT   = 7	# [ C_N_NOT  , node ]
	C_N_BIN   = 8	# [ C_N_BIN  , operator, left, right ]
	C_N_CALL  = 9	# [ C_N_CALL , name, [args] ]
	C_N_AGG   = 10	# [ C_N_AGG  , aggregate id ]
	C_N_ERR   = 11	# [ C_N_ERR  , message ]

# Token types
	C_T_NUM   = 1
	C_T_STR   = 2
	C_T_ID    = 3
	C_T_PARAM = 4
	C_T_SYS   = 5
	C_T_OP    = 6
	C_T_LP    = 7
	C_T_RP    = 8
	C_T_COMMA = 9
	C_T_END   = 10

$aRptAggFunctions = [ "sum", "count", "avg", "min", "max", "first", "last" ]

# Tokenizer
#-----------------------------------------------------------------------------

func rptIsIdChar c
	return isalnum(c) or c = "_" or c = "." or ascii(c) >= 128

func rptIsIdStart c
	return isalpha(c) or c = "_" or ascii(c) >= 128

func rptTokenize cSource
	aTokens = []
	nLen = len(cSource)
	i = 1
	while i <= nLen {
		c = cSource[i]
		if c = " " or c = char(9) or c = char(10) or c = char(13) {
			i++
		elseif isdigit(c) or ( c = "." and i < nLen and isdigit(cSource[i+1]) )
			nStart = i
			while i <= nLen and ( isdigit(cSource[i]) or cSource[i] = "." ) { i++ }
			aTokens + [ C_T_NUM, number(substr(cSource, nStart, i - nStart)) ]
		elseif c = '"' or c = "'"
			cQuote = c
			i++
			cText = ""
			while i <= nLen {
				if cSource[i] = cQuote {
					if i < nLen and cSource[i+1] = cQuote {	# doubled quote
						cText += cQuote
						i += 2
						loop
					}
					exit
				}
				cText += cSource[i]
				i++
			}
			i++
			aTokens + [ C_T_STR, cText ]
		elseif c = "["
			nEnd = 0
			for j = i + 1 to nLen {
				if cSource[j] = "]" { nEnd = j exit }
			}
			if nEnd = 0 { nEnd = nLen + 1 }
			aTokens + [ C_T_ID, trim(substr(cSource, i + 1, nEnd - i - 1)) ]
			i = nEnd + 1
		elseif c = "@" or c = "#"
			nStart = i + 1
			i++
			while i <= nLen and rptIsIdChar(cSource[i]) { i++ }
			if c = "@" {
				aTokens + [ C_T_PARAM, substr(cSource, nStart, i - nStart) ]
			else
				aTokens + [ C_T_SYS, lower(substr(cSource, nStart, i - nStart)) ]
			}
		elseif rptIsIdStart(c)
			nStart = i
			while i <= nLen and rptIsIdChar(cSource[i]) { i++ }
			cWord = substr(cSource, nStart, i - nStart)
			cLower = lower(cWord)
			if cLower = "and" or cLower = "or" or cLower = "not" {
				aTokens + [ C_T_OP, cLower ]
			else
				aTokens + [ C_T_ID, cWord ]
			}
		elseif c = "("
			aTokens + [ C_T_LP, c ]
			i++
		elseif c = ")"
			aTokens + [ C_T_RP, c ]
			i++
		elseif c = ","
			aTokens + [ C_T_COMMA, c ]
			i++
		else
			# Operators : one or two characters
			cTwo = ""
			if i < nLen { cTwo = substr(cSource, i, 2) }
			if cTwo = "<=" or cTwo = ">=" or cTwo = "!=" or
			   cTwo = "&&" or cTwo = "||" {
				aTokens + [ C_T_OP, cTwo ]
				i += 2
			else
				aTokens + [ C_T_OP, c ]
				i++
			}
		}
	}
	aTokens + [ C_T_END, "" ]
	return aTokens

# Evaluator
#-----------------------------------------------------------------------------
# oCtx must provide : fieldValue(cName) paramValue(cName) sysValue(cName) aggValue(nID)

func rptEval aNode, oCtx
	switch aNode[1] {
		case C_N_NUM	return aNode[2]
		case C_N_STR	return aNode[2]
		case C_N_FIELD	return oCtx.fieldValue(aNode[2])
		case C_N_PARAM	return oCtx.paramValue(aNode[2])
		case C_N_SYS	return oCtx.sysValue(aNode[2])
		case C_N_AGG	return oCtx.aggValue(aNode[2])
		case C_N_NEG	return - rptNum( rptEval(aNode[2], oCtx) )
		case C_N_NOT	return not rptBool( rptEval(aNode[2], oCtx) )
		case C_N_BIN	return rptEvalBinary(aNode, oCtx)
		case C_N_CALL	return rptEvalCall(aNode[2], aNode[3], oCtx)
		case C_N_ERR	return "#Error: " + aNode[2]
	}
	return ""

func rptEvalBinary aNode, oCtx
	cOp = aNode[2]
	# Short circuit operators
	if cOp = "and" {
		if not rptBool( rptEval(aNode[3], oCtx) ) { return 0 }
		return rptBool( rptEval(aNode[4], oCtx) )
	elseif cOp = "or"
		if rptBool( rptEval(aNode[3], oCtx) ) { return 1 }
		return rptBool( rptEval(aNode[4], oCtx) )
	}
	a = rptEval(aNode[3], oCtx)
	b = rptEval(aNode[4], oCtx)
	switch cOp {
		case "+"
			if isnumber(a) and isnumber(b) { return a + b }
			if rptIsNumberLike(a) and rptIsNumberLike(b) {
				return rptNum(a) + rptNum(b)
			}
			return rptStr(a) + rptStr(b)
		case "-"	return rptNum(a) - rptNum(b)
		case "*"	return rptNum(a) * rptNum(b)
		case "/"
			nB = rptNum(b)
			if nB = 0 { return 0 }
			return rptNum(a) / nB
		case "%"
			nB = rptNum(b)
			if nB = 0 { return 0 }
			return floor(rptNum(a)) % floor(nB)
		case "^"	return pow(rptNum(a), rptNum(b))
		case "&"	return rptStr(a) + rptStr(b)
		case "="	return rptCompare(a, b) = 0
		case "!="	return rptCompare(a, b) != 0
		case "<"	return rptCompare(a, b) < 0
		case ">"	return rptCompare(a, b) > 0
		case "<="	return rptCompare(a, b) <= 0
		case ">="	return rptCompare(a, b) >= 0
	}
	return ""

func rptEvalArgs aArgs, oCtx
	aValues = []
	for aArg in aArgs { aValues + rptEval(aArg, oCtx) }
	return aValues

func rptEvalCall cName, aArgs, oCtx
	nArgs = len(aArgs)
	# Lazy functions
	if cName = "iif" or cName = "if" {
		if nArgs < 2 { return "" }
		if rptBool( rptEval(aArgs[1], oCtx) ) { return rptEval(aArgs[2], oCtx) }
		if nArgs >= 3 { return rptEval(aArgs[3], oCtx) }
		return ""
	}
	v = rptEvalArgs(aArgs, oCtx)
	if nArgs = 0 { v = [""] }
	switch cName {
		case "arabicdigits"	return rptArabicDigits(rptStr(v[1]))
		case "roman"	return rptRoman(rptNum(v[1]), false)
		case "romanlower"	return rptRoman(rptNum(v[1]), true)
		case "alpha"	return rptAlpha(rptNum(v[1]))
		case "upper"	return upper(rptStr(v[1]))
		case "lower"	return lower(rptStr(v[1]))
		case "trim"	return trim(rptStr(v[1]))
		case "len"	return len(rptStr(v[1]))
		case "string"	return rptStr(v[1])
		case "number"	return rptNum(v[1])
		case "left"	return left(rptStr(v[1]), rptNum(v[2]))
		case "right"	return right(rptStr(v[1]), rptNum(v[2]))
		case "substr"
			# Same forms as Ring : (s,str) position, (s,pos) (s,pos,count) part, (s,old,new) replace
			if nArgs = 2 {
				if isnumber(v[2]) { return substr(rptStr(v[1]), v[2]) }
				return substr(rptStr(v[1]), rptStr(v[2]))
			}
			if nArgs >= 3 {
				if isnumber(v[2]) { return substr(rptStr(v[1]), v[2], rptNum(v[3])) }
				return substr(rptStr(v[1]), rptStr(v[2]), rptStr(v[3]))
			}
			return rptStr(v[1])
		case "copy"	return rptRepeat(rptStr(v[1]), rptNum(v[2]))
		case "reverse"	return reverse(rptStr(v[1]))
		case "char"	return char(rptNum(v[1]))
		case "ascii"	return ascii(rptStr(v[1]))
		case "isnumber"	return isnumber(v[1])
		case "isstring"	return isstring(v[1])
		case "isalpha"	return isalpha(rptStr(v[1]))
		case "isdigit"	return isdigit(rptStr(v[1]))
		case "padleft"
			cPad = " "
			if nArgs >= 3 { cPad = rptStr(v[3]) }
			return rptPadLeft(rptStr(v[1]), rptNum(v[2]), cPad)
		case "padright"
			cPad = " "
			if nArgs >= 3 { cPad = rptStr(v[3]) }
			return rptPadRight(rptStr(v[1]), rptNum(v[2]), cPad)
		case "round"
			if nArgs >= 2 { return rptRound(rptNum(v[1]), rptNum(v[2])) }
			return rptRound(rptNum(v[1]), 0)
		case "floor"	return floor(rptNum(v[1]))
		case "ceil"	return ceil(rptNum(v[1]))
		case "fabs"	return fabs(rptNum(v[1]))
		case "exp"	return exp(rptNum(v[1]))
		case "log"	return log(rptNum(v[1]))
		case "log10"	return log10(rptNum(v[1]))
		case "sin"	return sin(rptNum(v[1]))
		case "cos"	return cos(rptNum(v[1]))
		case "tan"	return tan(rptNum(v[1]))
		case "asin"	return asin(rptNum(v[1]))
		case "acos"	return acos(rptNum(v[1]))
		case "atan"	return atan(rptNum(v[1]))
		case "atan2"	return atan2(rptNum(v[1]), rptNum(v[2]))
		case "sqrt"	return sqrt(rptNum(v[1]))
		case "pow"	return pow(rptNum(v[1]), rptNum(v[2]))
		case "min"
			nMin = v[1]
			for x in v { if rptCompare(x, nMin) < 0 { nMin = x } }
			return nMin
		case "max"
			nMax = v[1]
			for x in v { if rptCompare(x, nMax) > 0 { nMax = x } }
			return nMax
		case "format"
			cFormat = ""
			if nArgs >= 2 { cFormat = rptStr(v[2]) }
			return rptFormat(v[1], cFormat)
		case "isnull"	return rptIsEmpty(v[1])
		case "isempty"	return rptIsEmpty(v[1])
		case "coalesce"
			for x in v { if not rptIsEmpty(x) { return x } }
			return ""
		case "nz"
			if rptIsEmpty(v[1]) and nArgs >= 2 { return v[2] }
			if rptIsEmpty(v[1]) { return 0 }
			return v[1]
		case "date"	return date()
		case "time"	return time()
		case "now"	return date() + " " + time()
		case "year"
			aDate = rptParseDate(v[1])
			if len(aDate) = 0 { return 0 }
			return aDate[1]
		case "month"
			aDate = rptParseDate(v[1])
			if len(aDate) = 0 { return 0 }
			return aDate[2]
		case "day"
			aDate = rptParseDate(v[1])
			if len(aDate) = 0 { return 0 }
			return aDate[3]
		case "adddays"	return rptAddDays(v[1], rptNum(v[2]))
		case "diffdays"
			aD1 = rptParseDate(v[1])
			aD2 = rptParseDate(v[2])
			if len(aD1) = 0 or len(aD2) = 0 { return 0 }
			return rptDaysFromCivil(aD1[1],aD1[2],aD1[3]) - rptDaysFromCivil(aD2[1],aD2[2],aD2[3])
		case "dayname"
			aDate = rptParseDate(v[1])
			if len(aDate) = 0 { return "" }
			if nArgs >= 2 and lower(rptStr(v[2])) = "ar" { return $aRptDayNamesAr[rptDayOfWeek(aDate[1],aDate[2],aDate[3])] }
			return $aRptDayNames[rptDayOfWeek(aDate[1],aDate[2],aDate[3])]
		case "monthname"
			if rptNum(v[1]) < 1 or rptNum(v[1]) > 12 { return "" }
			if nArgs >= 2 and lower(rptStr(v[2])) = "ar" { return $aRptMonthNamesAr[rptNum(v[1])] }
			return $aRptMonthNames[rptNum(v[1])]
		case "space"	return rptRepeat(" ", rptNum(v[1]))
	}
	return "#Error: unknown function " + cName

# Aggregates registry
#-----------------------------------------------------------------------------
# Every aggregate call found in the report (sum(price), count() ...) is registered
# here. The generator updates the accumulators while processing the records.

class ReportAggregates

	aFunc  = []
	aArg   = []		# AST of the argument ( [] for count() )
	aScope = []		# C_SCOPE_*
	aLevel = []		# group level (for C_SCOPE_GROUP)
	aState = []		# [ count, sum, min, max, first, last, hasValue ]
	aTotal = []		# grand totals (report scope) used by header bands

	func register cFunc, aArgNode, nScope, nLevel
		aFunc + cFunc
		aArg + aArgNode
		aScope + nScope
		aLevel + nLevel
		aState + newState()
		aTotal + newState()
		return len(aFunc)

	func newState
		return [ 0, 0, 0, 0, 0, 0, false ]

	func count
		return len(aFunc)

	func hasAny
		return len(aFunc) > 0

	func reset nScope, nLevel
		# Reset the accumulators of a scope (groups : this level and deeper levels)
		nLenFunc = len(aFunc)
		for i = 1 to nLenFunc {
			if aScope[i] = nScope {
				if nScope != C_SCOPE_GROUP or aLevel[i] >= nLevel {
					aState[i] = newState()
				}
			}
		}

	func resetAll
		nLenFunc = len(aFunc)
		for i = 1 to nLenFunc {
			aState[i] = newState()
		}

	func resetTotals
		nLenFunc = len(aFunc)
		for i = 1 to nLenFunc {
			aTotal[i] = newState()
		}

	func accumulate oCtx, nScope, lTotals
		# Add the current record of the context to the accumulators
		nLenFunc = len(aFunc)
		for i = 1 to nLenFunc {
			if aScope[i] = nScope or ( lTotals and aScope[i] = C_SCOPE_REPORT ) {
				if len(aArg[i]) = 0 {
					v = 1
				else
					v = rptEval(aArg[i], oCtx)
				}
				if lTotals { update(aTotal, i, v) else update(aState, i, v) }
			}
		}

	func update aStates, i, v
		cFunc = aFunc[i]
		if cFunc = "count" {
			if len(aArg[i]) = 0 or not rptIsEmpty(v) { aStates[i][1]++ }
			return
		}
		if rptIsEmpty(v) { return }
		if cFunc = "sum" or cFunc = "avg" {
			aStates[i][1]++
			aStates[i][2] += rptNum(v)
		elseif cFunc = "min"
			if not aStates[i][7] or rptCompare(v, aStates[i][3]) < 0 { aStates[i][3] = v }
			aStates[i][7] = true
		elseif cFunc = "max"
			if not aStates[i][7] or rptCompare(v, aStates[i][4]) > 0 { aStates[i][4] = v }
			aStates[i][7] = true
		elseif cFunc = "first"
			if not aStates[i][7] { aStates[i][5] = v }
			aStates[i][7] = true
		elseif cFunc = "last"
			aStates[i][6] = v
			aStates[i][7] = true
		}

	func value i, lGrandTotal
		if lGrandTotal and aScope[i] = C_SCOPE_REPORT {
			return result(aTotal, i)
		}
		return result(aState, i)

	func result aStates, i
		cFunc = aFunc[i]
		switch cFunc {
			case "count"	return aStates[i][1]
			case "sum"	return aStates[i][2]
			case "avg"
				if aStates[i][1] = 0 { return 0 }
				return aStates[i][2] / aStates[i][1]
			case "min"	return aStates[i][3]
			case "max"	return aStates[i][4]
			case "first"	return aStates[i][5]
			case "last"	return aStates[i][6]
		}
		return 0

# Parser
#-----------------------------------------------------------------------------

class ReportExprParser

	aTokens = []
	nPos = 1
	cError = ""
	oAggs = NULL
	nScope = C_SCOPE_REPORT
	nLevel = 0

	func init oAggregates
		oAggs = ref(oAggregates)

	func parse cSource, nDefaultScope, nDefaultLevel
		# Returns the AST. Syntax errors return an C_N_ERR node
		nScope = nDefaultScope
		nLevel = nDefaultLevel
		cError = ""
		aTokens = rptTokenize(cSource)
		nPos = 1
		aNode = parseOr()
		if cError = "" and peekType() != C_T_END {
			cError = "Unexpected '" + peekValue() + "'"
		}
		if cError != "" { return [ C_N_ERR, cError ] }
		return aNode

	func peekType
		return aTokens[nPos][1]

	func peekValue
		return aTokens[nPos][2]

	func isOp cOp
		return aTokens[nPos][1] = C_T_OP and aTokens[nPos][2] = cOp

	func advance
		if nPos < len(aTokens) { nPos++ }

	func parseOr
		aLeft = parseAnd()
		while isOp("or") or isOp("||") {
			advance()
			aRight = parseAnd()
			aNew = [ C_N_BIN, "or", aLeft, aRight ]
			aLeft = aNew
		}
		return aLeft

	func parseAnd
		aLeft = parseNot()
		while isOp("and") or isOp("&&") {
			advance()
			aRight = parseNot()
			aNew = [ C_N_BIN, "and", aLeft, aRight ]
			aLeft = aNew
		}
		return aLeft

	func parseNot
		if isOp("not") or isOp("!") {
			advance()
			return [ C_N_NOT, parseNot() ]
		}
		return parseCompare()

	func parseCompare
		aLeft = parseConcat()
		while peekType() = C_T_OP and 
		      ( find(["=","!=","<",">","<=",">="], peekValue()) > 0 ) {
			cOp = peekValue()
			advance()
			aRight = parseConcat()
			aNew = [ C_N_BIN, cOp, aLeft, aRight ]
			aLeft = aNew
		}
		return aLeft

	func parseConcat
		aLeft = parseAdd()
		while isOp("&") {
			advance()
			aRight = parseAdd()
			aNew = [ C_N_BIN, "&", aLeft, aRight ]
			aLeft = aNew
		}
		return aLeft

	func parseAdd
		aLeft = parseMul()
		while isOp("+") or isOp("-") {
			cOp = peekValue()
			advance()
			aRight = parseMul()
			aNew = [ C_N_BIN, cOp, aLeft, aRight ]
			aLeft = aNew
		}
		return aLeft

	func parseMul
		aLeft = parseUnary()
		while isOp("*") or isOp("/") or isOp("%") {
			cOp = peekValue()
			advance()
			aRight = parseUnary()
			aNew = [ C_N_BIN, cOp, aLeft, aRight ]
			aLeft = aNew
		}
		return aLeft

	func parseUnary
		if isOp("-") {
			advance()
			return [ C_N_NEG, parseUnary() ]
		elseif isOp("+")
			advance()
			return parseUnary()
		}
		return parsePower()

	func parsePower
		aLeft = parsePrimary()
		if isOp("^") {
			advance()
			return [ C_N_BIN, "^", aLeft, parseUnary() ]
		}
		return aLeft

	func parsePrimary
		nType = peekType()
		value = peekValue()
		switch nType {
			case C_T_NUM
				advance()
				return [ C_N_NUM, value ]
			case C_T_STR
				advance()
				return [ C_N_STR, value ]
			case C_T_PARAM
				advance()
				return [ C_N_PARAM, lower(value) ]
			case C_T_SYS
				advance()
				return [ C_N_SYS, value ]
			case C_T_LP
				advance()
				aNode = parseOr()
				if peekType() = C_T_RP { advance() else cError = "Missing )" }
				return aNode
			case C_T_ID
				advance()
				if peekType() = C_T_LP { return parseCall(lower(value)) }
				cLower = lower(value)
				switch cLower {
					case "true"
						return [ C_N_NUM, 1 ]
					case "false"
						return [ C_N_NUM, 0 ]
					case "null"
						return [ C_N_STR, "" ]
				}
				return [ C_N_FIELD, value ]
		}
		if cError = "" { cError = "Unexpected '" + value + "'" }
		advance()
		return [ C_N_STR, "" ]

	func parseCall cName
		advance()	# (
		aArgs = []
		if peekType() != C_T_RP {
			aArgs + parseOr()
			while peekType() = C_T_COMMA {
				advance()
				aArgs + parseOr()
			}
		}
		if peekType() = C_T_RP { advance() else cError = "Missing ) after " + cName }
		if find($aRptAggFunctions, cName) > 0 {
			return makeAggregate(cName, aArgs)
		}
		return [ C_N_CALL, cName, aArgs ]

	func makeAggregate cName, aArgs
		# min()/max() with 2+ arguments are normal functions
		nScopeType = nScope
		nGroupLevel = nLevel
		aArgNode = []
		if len(aArgs) >= 1 { aArgNode = aArgs[1] }
		if len(aArgs) = 2 and aArgs[2][1] = C_N_STR {
			cScope = lower(aArgs[2][2])
			lIsScope = true
			if cScope = "report" {
				nScopeType = C_SCOPE_REPORT
			elseif cScope = "page"
				nScopeType = C_SCOPE_PAGE
			elseif cScope = "group"
				nScopeType = C_SCOPE_GROUP
				if nGroupLevel = 0 { nGroupLevel = 1 }
			elseif left(cScope,5) = "group" and rptIsNumeric(substr(cScope,6))
				nScopeType = C_SCOPE_GROUP
				nGroupLevel = number(substr(cScope,6))
			else
				lIsScope = false
			}
			if not lIsScope and ( cName = "min" or cName = "max" ) {
				return [ C_N_CALL, cName, aArgs ]
			}
		elseif len(aArgs) > 1
			if cName = "min" or cName = "max" { return [ C_N_CALL, cName, aArgs ] }
		}
		if nScopeType = C_SCOPE_GROUP and nGroupLevel = 0 { nScopeType = C_SCOPE_REPORT }
		nID = oAggs.register(cName, aArgNode, nScopeType, nGroupLevel)
		return [ C_N_AGG, nID ]

