/*
**	Project : Ring Report Designer
**	File    : libraries/reportlib/utils.ring
**	Purpose : General helper functions (numbers, strings, colors, files, JSON)
*/

load "jsonlib.ring"
load "tokenslib.ring"			# checkRingCode : the security check of the report files (a report file is Ring code, a list)

$aRptKeyCache = []			# [ key, true if :key can be written in a file ] (keywords of Ring must be written as strings)

# Numbers and Strings
#-----------------------------------------------------------------------------

func rptU nMM
	# Millimeters to layout units (integer)
	return floor( nMM * C_RPT_UNIT + 0.5 )

func rptIsNumeric cStr
	# True if the string looks like a number (e.g. "12", "-3.5", ".5")
	cStr = trim(cStr)
	nLen = len(cStr)
	if nLen = 0 { return false }
	nDots = 0
	nDigits = 0
	for i = 1 to nLen {
		c = cStr[i]
		if isdigit(c) {
			nDigits++
		elseif c = "." 
			nDots++
			if nDots > 1 { return false }
		elseif c = "-" or c = "+"
			if i != 1 { return false }
		else
			return false
		}
	}
	return nDigits > 0

func rptNum value
	# Convert any value to a number (non numeric values become 0)
	if isnumber(value) { return value }
	if isstring(value) and rptIsNumeric(value) { return number(trim(value)) }
	return 0

func rptIsNumberLike value
	return isnumber(value) or ( isstring(value) and rptIsNumeric(value) )

func rptIsEmpty value
	# Empty string (comparing numbers with "" is not safe in Ring)
	return isstring(value) and value = ""

func rptBool value
	# Convert any value to boolean (0/1)
	if isnumber(value) { return value != 0 }
	if isstring(value) {
		cValue = lower(trim(value))
		return not ( cValue = "" or cValue = "0" or cValue = "false" or cValue = "no" )
	}
	return false

func rptRound nValue, nDecimals
	nPower = pow(10, nDecimals)
	if nValue < 0 {
		return - floor( (-nValue) * nPower + 0.5 ) / nPower
	}
	return floor( nValue * nPower + 0.5 ) / nPower

func rptStr value
	# Convert any value to a string without depending on decimals() setting
	if isstring(value) { return value }
	if isnumber(value) { return rptNumberToStr(value) }
	if islist(value) { return "[list]" }
	if isobject(value) { return "[object]" }
	return ""

func rptNumberToStr nValue
	if nValue = floor(nValue) and fabs(nValue) < 1000000000000000 { return "" + floor(nValue) }
	return rptFormatNumber(nValue, "0.########")

func rptKeepExprLtr cText
	# Design mode of a right to left text : every {expression} is a left to right piece, so that
	# {@company} is not shown as {company@} (LRE ... PDF are the Unicode embedding marks)
	if substr(cText, "{") = 0 { return cText }
	cOut = ""
	nDepth = 0
	nLenText = len(cText)
	for i = 1 to nLenText {
		c = cText[i]
		if c = "{" {
			if nDepth = 0 { cOut += char(226) + char(128) + char(170) }
			nDepth++
		}
		cOut += c
		if c = "}" and nDepth > 0 {
			nDepth--
			if nDepth = 0 { cOut += char(226) + char(128) + char(172) }
		}
	}
	return cOut

func rptArabicDigits cText
	# 0-9 -> Arabic-Indic digits (U+0660..), "," -> U+066C, "." -> U+066B (UTF-8 strings)
	cOut = ""
	nLenText = len(cText)
	for i = 1 to nLenText {
		c = cText[i]
		if isdigit(c) {
			cOut += char(217) + char(160 + ascii(c) - 48)
		elseif c = ","
			cOut += char(217) + char(172)
		elseif c = "."
			cOut += char(217) + char(171)
		else
			cOut += c
		}
	}
	return cOut

func rptRepeat cStr, nCount
	cOut = ""
	for i = 1 to nCount { cOut += cStr }
	return cOut

func rptPadLeft cStr, nLen, cChar
	if len(cStr) >= nLen { return cStr }
	return rptRepeat(cChar, nLen - len(cStr)) + cStr

func rptPadRight cStr, nLen, cChar
	if len(cStr) >= nLen { return cStr }
	return cStr + rptRepeat(cChar, nLen - len(cStr))

func rptMin a, b
	if a < b { return a }
	return b

func rptMax a, b
	if a > b { return a }
	return b

func rptClamp nValue, nMin, nMax
	if nValue < nMin { return nMin }
	if nValue > nMax { return nMax }
	return nValue

func rptSnap nValue, nGrid
	# Snap a value to a grid
	if nGrid <= 0 { return nValue }
	return floor( nValue / nGrid + 0.5 ) * nGrid

# Colors
#-----------------------------------------------------------------------------
# Colors are stored as "#RRGGBB" strings (empty string = transparent/none)

func rptHexDigit c
	c = lower(c)
	if isdigit(c) { return ascii(c) - 48 }
	if ascii(c) >= 97 and ascii(c) <= 102 { return ascii(c) - 87 }
	return 0

func rptColorToRGB cColor
	# Return [r,g,b]
	if len(cColor) != 7 or cColor[1] != "#" { return [0,0,0] }
	return [
		rptHexDigit(cColor[2]) * 16 + rptHexDigit(cColor[3]),
		rptHexDigit(cColor[4]) * 16 + rptHexDigit(cColor[5]),
		rptHexDigit(cColor[6]) * 16 + rptHexDigit(cColor[7])
	]

func rptRGBToColor r, g, b
	return "#" + rptPadLeft(hex(r),2,"0") + rptPadLeft(hex(g),2,"0") + rptPadLeft(hex(b),2,"0")

func rptQColor cColor
	# Create a qColor object from "#RRGGBB"
	aRGB = rptColorToRGB(cColor)
	return new qColor() { setRgb(aRGB[1], aRGB[2], aRGB[3], 255) }

func rptQColorAlpha cColor, nAlpha
	aRGB = rptColorToRGB(cColor)
	return new qColor() { setRgb(aRGB[1], aRGB[2], aRGB[3], nAlpha) }

func rptLightenColor cColor, nPercent
	aRGB = rptColorToRGB(cColor)
	for i = 1 to 3 {
		aRGB[i] = floor( aRGB[i] + (255 - aRGB[i]) * nPercent / 100 )
	}
	return rptRGBToColor(aRGB[1],aRGB[2],aRGB[3])

# Lists / Hash tables
#-----------------------------------------------------------------------------

func rptIsHashRow aRow
	# A hash row is a list of [ "key", value ] pairs
	if not islist(aRow) or len(aRow) = 0 { return false }
	aFirst = aRow[1]
	return islist(aFirst) and len(aFirst) = 2 and isstring(aFirst[1])

func rptHasKey aHash, cKey
	# A string index is a hash table lookup in Ring (a missing key gives ""), the search is only needed for ""
	if not isstring(cKey) { return find(aHash, cKey, 1) > 0 }
	xValue = aHash[cKey]
	if not (isstring(xValue) and xValue = "") { return true }
	return find(aHash, cKey, 1) > 0

func rptGet aHash, cKey, defaultValue
	# Read a value from a hash table (list of pairs) with a default value
	if not isstring(cKey) {
		nPos = find(aHash, cKey, 1)
		if nPos = 0 { return defaultValue }
		return aHash[nPos][2]
	}
	xValue = aHash[cKey]
	if isstring(xValue) and xValue = "" and find(aHash, cKey, 1) = 0 { return defaultValue }
	return xValue

func rptIndexOf aList, value
	return find(aList, value)

func rptMergeSort aKeys, aIdx, lDesc
	# Stable merge sort of the indexes aIdx by the keys in aKeys (aKeys[idx])
	# Keys can be numbers or strings. Returns the sorted index list
	nLen = len(aIdx)
	if nLen < 2 { return aIdx }
	nMid = floor(nLen / 2)
	aLeft = []
	aRight = []
	for i = 1 to nMid { aLeft + aIdx[i] }
	for i = nMid + 1 to nLen { aRight + aIdx[i] }
	aLeft = rptMergeSort(aKeys, aLeft, lDesc)
	aRight = rptMergeSort(aKeys, aRight, lDesc)
	aOut = []
	i = 1
	j = 1
	nLeftLen = len(aLeft)
	nRightLen = len(aRight)
	while i <= nLeftLen and j <= nRightLen {
		nCmp = rptCompare(aKeys[aRight[j]], aKeys[aLeft[i]])
		if lDesc { nCmp = - nCmp }
		if nCmp < 0 {
			aOut + aRight[j]
			j++
		else
			aOut + aLeft[i]
			i++
		}
	}
	while i <= nLeftLen { aOut + aLeft[i]  i++ }
	while j <= nRightLen { aOut + aRight[j] j++ }
	return aOut

func rptCompare a, b
	# Compare two values : numbers numerically, otherwise as text (case insensitive)
	if rptIsNumberLike(a) and rptIsNumberLike(b) {
		nA = rptNum(a)
		nB = rptNum(b)
		if nA < nB { return -1 }
		if nA > nB { return 1 }
		return 0
	}
	cA = lower(rptStr(a))
	cB = lower(rptStr(b))
	return strcmp(cA, cB)

# Files and JSON
#-----------------------------------------------------------------------------

func rptFileName cPath
	# File name without the folder
	cPath = substr(cPath, "\", "/")
	nPos = 0
	nLenPath = len(cPath)
	for i = nLenPath to 1 step -1 {
		if cPath[i] = "/" { nPos = i exit }
	}
	return substr(cPath, nPos + 1)

func rptFileDir cPath
	cPath = substr(cPath, "\", "/")
	nLenPath = len(cPath)
	for i = nLenPath to 1 step -1 {
		if cPath[i] = "/" { return left(cPath, i - 1) }
	}
	return ""

func rptBaseName cPath
	cName = rptFileName(cPath)
	nLenName = len(cName)
	for i = nLenName to 1 step -1 {
		if cName[i] = "." { return left(cName, i - 1) }
	}
	return cName

func rptIsAbsolutePath cPath
	return len(cPath) > 1 and ( cPath[2] = ":" or left(cPath,1) = "/" or left(cPath,2) = "\\" )

func rptResolvePath cPath, cBaseDir
	# Resolve a (possibly relative) file path against a base directory
	cPath = substr(cPath, "\", "/")
	if cPath = "" or rptIsAbsolutePath(cPath) or cBaseDir = "" { return cPath }
	return cBaseDir + "/" + cPath

func rptReadText cFile
	if not fexists(cFile) { return "" }
	return read(cFile)

func rptWriteText cFile, cText
	write(cFile, cText)

func rptListToJson aList
	# list2json does not escape the strings : do it here (quotes, backslashes, new lines)
	return list2json(rptJsonSafe(aList))

func rptJsonSafe xValue
	if isstring(xValue) {
		cBack = char(92)
		xValue = substr(xValue, cBack, cBack + cBack)
		xValue = substr(xValue, '"', cBack + '"')
		xValue = substr(xValue, char(13), "")
		xValue = substr(xValue, char(10), cBack + "n")
		xValue = substr(xValue, char(9), cBack + "t")
		return xValue
	}
	if islist(xValue) {
		aOut = []
		for xItem in xValue { aOut + rptJsonSafe(xItem) }
		return aOut
	}
	return xValue

func rptJsonToList cJson
	return json2list(cJson)

func rptCurrentDir
	return substr(currentdir(), "\", "/")

func rptIsLinux
	return isLinux()

# Error reporting (the engine never shows dialogs - the host decides)

func rptSetError cMsg
	$cRptLastError = cMsg
	return false

func rptLastError
	return $cRptLastError

# split() raises an error for an empty string; this returns an empty list
func rptSplit cText, cSeparator
	if len(cText) = 0 { return [] }
	return split(cText, cSeparator)

func rptRoman nValue, lLower
	# 1 -> I, 4 -> IV ... (1..3999), other values are returned as text
	nValue = floor(nValue)
	if nValue < 1 or nValue > 3999 { return "" + nValue }
	aVals = [ 1000, 900, 500, 400, 100, 90, 50, 40, 10, 9, 5, 4, 1 ]
	aSyms = [ "M", "CM", "D", "CD", "C", "XC", "L", "XL", "X", "IX", "V", "IV", "I" ]
	cOut = ""
	nLenVals = len(aVals)
	for i = 1 to nLenVals {
		while nValue >= aVals[i] {
			cOut += aSyms[i]
			nValue -= aVals[i]
		}
	}
	if lLower { return lower(cOut) }
	return cOut

func rptAlpha nValue
	# 1 -> A, 26 -> Z, 27 -> AA
	nValue = floor(nValue)
	if nValue < 1 { return "" + nValue }
	cOut = ""
	while nValue > 0 {
		nRem = (nValue - 1) % 26
		cOut = char(65 + nRem) + cOut
		nValue = floor((nValue - 1) / 26)
	}
	return cOut

func rptParseStyle cSet
	# "color=#c62828; bold=1; fill=#ffebee" -> [ [ "color", "#c62828" ], [ "bold", 1 ], ... ]
	aOut = []
	for cPart in rptSplit(cSet, ";") {
		nEq = substr(cPart, "=")
		if nEq < 2 { loop }
		cKey = lower(trim(left(cPart, nEq - 1)))
		cVal = trim(substr(cPart, nEq + 1))
		if cKey = "" { loop }
		lNum = ( cVal != "" and cVal != "-" and cVal != "." )
		nLenVal = len(cVal)
		for i = 1 to nLenVal {
			if not find([ "0","1","2","3","4","5","6","7","8","9","." ], substr(cVal, i, 1)) and not ( i = 1 and substr(cVal, 1, 1) = "-" ) {
				lNum = false
				exit
			}
		}
		if lNum { aOut + [ cKey, 0 + cVal ] else aOut + [ cKey, cVal ] }
	}
	return aOut

func rptCsvPrefix cTag, aRow
	# CSV "all" mode : the band name is the first cell
	aOut = aRow
	insert(aOut, 0, cTag)
	return aOut

# The report file : a Ring list
#-----------------------------------------------------------------------------
# The file is Ring code that sets one list, like the forms of the Ring Form Designer :
#
#	# Ring Report Designer File
#	aReport = [ :version = 1, :title = "Sales", :bands = [ [ :type = "detail", ... ] ] ]
#
# Writing : rptListToCode(aList). Reading : rptCodeToList(cText), the text is checked with
# checkRingCode (tokenslib) before it is evaluated : the code can have only literals, names,
# lists, + and = (no keywords, no calls, no braces), so a report file cannot run a program.

func rptListToCode aList
	cText = "# Ring Report Designer File" + nl + "aReport = " + rptCodeValue(aList, 0) + nl + "# End of Ring Report Designer File" + nl
	return cText

func rptCodeValue xValue, nTabs
	if isstring(xValue) { return rptStringLiteral(xValue) }
	if isnumber(xValue) { return rptNumberLiteral(xValue) }
	if not islist(xValue) { return '""' }
	nCount = len(xValue)
	if nCount = 0 { return "[]" }
	lFlat = true
	for xItem in xValue {
		if islist(xItem) { lFlat = false }
	}
	if lFlat {
		cLine = "[ "
		for i = 1 to nCount {
			if i > 1 { cLine += ", " }
			cLine += rptCodeValue(xValue[i], 0)
		}
		return cLine + " ]"
	}
	cTabs = copy(char(9), nTabs + 1)
	cOut = "[" + nl
	for i = 1 to nCount {
		if islist(xValue[i]) and len(xValue[i]) = 2 and isstring(xValue[i][1]) and rptKeyOk(xValue[i][1]) {
			cOut += cTabs + ":" + xValue[i][1] + " = " + rptCodeValue(xValue[i][2], nTabs + 1)
		else
			cOut += cTabs + rptCodeValue(xValue[i], nTabs + 1)
		}
		if i < nCount { cOut += "," }
		cOut += nl
	}
	return cOut + copy(char(9), nTabs) + "]"

func rptNumberLiteral nValue
	if nValue = floor(nValue) and nValue > -1000000000000 and nValue < 1000000000000 { return "" + floor(nValue) }
	return "" + nValue

func rptStringLiteral cText
	# A Ring string has no escape characters : use a quote that is not in the text, or join pieces
	if substr(cText, '"') = 0 { return '"' + cText + '"' }
	if substr(cText, "'") = 0 { return "'" + cText + "'" }
	if substr(cText, "`") = 0 { return "`" + cText + "`" }
	cOut = ""
	cPiece = ""
	nLenText = len(cText)
	for i = 1 to nLenText {
		c = cText[i]
		if c = '"' {
			if cPiece != "" {
				if cOut != "" { cOut += " + " }
				cOut += '"' + cPiece + '"'
				cPiece = ""
			}
			if cOut != "" { cOut += " + " }
			cOut += "'" + '"' + "'"
		else
			cPiece += c
		}
	}
	if cPiece != "" {
		if cOut != "" { cOut += " + " }
		cOut += '"' + cPiece + '"'
	}
	return cOut

func rptKeyOk cKey
	# Can :key be written ? (a name, that is not a keyword of Ring: the security check refuses the keywords)
	if cKey = "" { return false }
	nLenKey = len(cKey)
	for i = 1 to nLenKey {
		c = cKey[i]
		if not (isalnum(c) or c = "_") { return false }
	}
	if isdigit(cKey[1]) { return false }
	lOk = $aRptKeyCache[cKey]
	if isnumber(lOk) { return lOk }
	lOk = checkRingCode([ :code = "aReport = [ :" + cKey + " = 1 ]" ]) = 1
	$aRptKeyCache + [ cKey, lOk ]
	return lOk

func rptDataToList cText
	# The rows of a sample data file for the designer : a Ring list or JSON (text starting with {).
	#	aSampleData = [ :products = [ [ "Espresso Machine", 249.00 ], ... ], :staff = [ [ :name = "Ali" ], ... ] ]
	# The list passes the same security check as a report file (literals only: no calls, no loading).
	# Returns [] and sets the error when the text is not safe or is not a list
	cTrim = trim(cText)
	if left(cTrim, 3) = char(239) + char(187) + char(191) { cTrim = trim(substr(cTrim, 4, len(cTrim))) }
	if left(cTrim, 1) = "{" { return rptJsonToList(cTrim) }
	if not checkRingCode([ :code = cTrim ]) {
		rptSetError("The sample data file did not pass the security check")
		return []
	}
	aSampleData = []
	try {
		eval(cTrim)
	catch
		rptSetError("The sample data file is not valid")
		return []
	}
	if not islist(aSampleData) {
		rptSetError("The sample data file is not valid")
		return []
	}
	return aSampleData

func rptCodeToList cText
	# The list of a report file. A file that is JSON ({ ... }) is read too (reports of older versions).
	# Returns [] and sets the error when the text is not safe or is not a list
	cTrim = trim(cText)
	if left(cTrim, 3) = char(239) + char(187) + char(191) { cTrim = trim(substr(cTrim, 4, len(cTrim))) }
	if left(cTrim, 1) = "{" { return rptJsonToList(cTrim) }
	if not checkRingCode([ :code = cTrim ]) {
		rptSetError("The report file did not pass the security check")
		return []
	}
	aReport = []
	try {
		eval(cTrim)
	catch
		rptSetError("The report file is not valid")
		return []
	}
	if not islist(aReport) {
		rptSetError("The report file is not valid")
		return []
	}
	return aReport
