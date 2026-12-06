/*
**	Project : Ring Report Designer
**	File    : libraries/reportlib/barcode.ring
**	Purpose : Barcode encoders (Code 39, EAN-13)
**
**	The encoders return [ aBars, nModules, cText ] where aBars is a list of
**	[ startModule, widthInModules ] dark bars.  The renderer scales the modules
**	to the element width.
*/

$aRptCode39 = [
	["0","nnnwwnwnn"],["1","wnnwnnnnw"],["2","nnwwnnnnw"],["3","wnwwnnnnn"],["4","nnnwwnnnw"],
	["5","wnnwwnnnn"],["6","nnwwwnnnn"],["7","nnnwnnwnw"],["8","wnnwnnwnn"],["9","nnwwnnwnn"],
	["A","wnnnnwnnw"],["B","nnwnnwnnw"],["C","wnwnnwnnn"],["D","nnnnwwnnw"],["E","wnnnwwnnn"],
	["F","nnwnwwnnn"],["G","nnnnnwwnw"],["H","wnnnnwwnn"],["I","nnwnnwwnn"],["J","nnnnwwwnn"],
	["K","wnnnnnnww"],["L","nnwnnnnww"],["M","wnwnnnnwn"],["N","nnnnwnnww"],["O","wnnnwnnwn"],
	["P","nnwnwnnwn"],["Q","nnnnnnwww"],["R","wnnnnnwwn"],["S","nnwnnnwwn"],["T","nnnnwnwwn"],
	["U","wwnnnnnnw"],["V","nwwnnnnnw"],["W","wwwnnnnnn"],["X","nwnnwnnnw"],["Y","wwnnwnnnn"],
	["Z","nwwnwnnnn"],["-","nwnnnnwnw"],[".","wwnnnnwnn"],[" ","nwwnnnwnn"],["*","nwnnwnwnn"],
	["$","nwnwnwnnn"],["/","nwnwnnnwn"],["+","nwnnnwnwn"],["%","nnnwnwnwn"]
]

$aRptEAN_L = ["0001101","0011001","0010011","0111101","0100011","0110001","0101111","0111011","0110111","0001011"]
$aRptEAN_G = ["0100111","0110011","0011011","0100001","0011101","0111001","0000101","0010001","0001001","0010111"]
$aRptEAN_R = ["1110010","1100110","1101100","1000010","1011100","1001110","1010000","1000100","1001000","1110100"]
$aRptEAN_P = ["LLLLLL","LLGLGG","LLGGLG","LLGGGL","LGLLGG","LGGLLG","LGGGLL","LGLGLG","LGLGGL","LGGLGL"]

func rptBarcode cKind, cData
	switch lower(cKind) {
		case "ean13"		return rptEAN13(cData)
		case "code128"		return rptCode128(cData, "CODE128")
		case "code128a"		return rptCode128(cData, "CODE128A")
		case "code128b"		return rptCode128(cData, "CODE128B")
		case "code128c"		return rptCode128(cData, "CODE128C")
	}
	return rptCode39(cData)

func rptBarsFromBits cBits
	# "10110" -> [ [1,1],[3,2] ]
	aBars = []
	nStart = 0
	nLenBits = len(cBits)
	for i = 1 to nLenBits {
		if cBits[i] = "1" {
			if nStart = 0 { nStart = i }
		else
			if nStart > 0 { aBars + [ nStart - 1, i - nStart ] nStart = 0 }
		}
	}
	if nStart > 0 { aBars + [ nStart - 1, len(cBits) - nStart + 1 ] }
	return aBars

func rptCode39 cData
	cData = upper(cData)
	cClean = ""
	nLenData = len(cData)
	for i = 1 to nLenData {
		if find($aRptCode39, cData[i], 1) > 0 and cData[i] != "*" { cClean += cData[i] }
	}
	cFull = "*" + cClean + "*"
	aBars = []
	nPos = 0
	nLenFull = len(cFull)
	for i = 1 to nLenFull {
		cPattern = $aRptCode39[ find($aRptCode39, cFull[i], 1) ][2]
		for j = 1 to 9 {
			if cPattern[j] = "w" { nWidth = 3 else nWidth = 1 }
			if j % 2 = 1 { aBars + [ nPos, nWidth ] }	# odd elements are bars
			nPos += nWidth
		}
		nPos += 1	# gap between characters
	}
	return [ aBars, nPos - 1, cClean ]

func rptEAN13Check cDigits12
	nSum = 0
	for i = 1 to 12 {
		nDigit = ascii(cDigits12[i]) - 48
		if i % 2 = 0 { nSum += nDigit * 3 else nSum += nDigit }
	}
	return ( 10 - nSum % 10 ) % 10

func rptEAN13 cData
	# Keep digits only, pad/truncate to 12 digits and add the check digit
	cDigits = ""
	nLenData = len(cData)
	for i = 1 to nLenData {
		if isdigit(cData[i]) { cDigits += cData[i] }
	}
	if len(cDigits) >= 13 { cDigits = left(cDigits, 12) }
	cDigits = rptPadLeft(cDigits, 12, "0")
	cDigits += rptEAN13Check(cDigits)
	nFirst = ascii(cDigits[1]) - 48
	cParity = $aRptEAN_P[nFirst + 1]
	cBits = "101"
	for i = 1 to 6 {
		nDigit = ascii(cDigits[i + 1]) - 48
		if cParity[i] = "L" { cBits += $aRptEAN_L[nDigit + 1] else cBits += $aRptEAN_G[nDigit + 1] }
	}
	cBits += "01010"
	for i = 7 to 12 {
		cBits += $aRptEAN_R[ ascii(cDigits[i + 1]) - 47 ]
	}
	cBits += "101"
	return [ rptBarsFromBits(cBits), len(cBits), cDigits ]

# QR Code (uses the ringqr library, see thirdparty/ringqr)
#------------------------------------------------------------------------------

func rptQRMatrix cData, cLevel
	# Returns [ modules per side, list of rows ] - each row is a string of "1" (dark) and "0"
	# Returns [ 0, [] ] when the text can not be encoded
	cLevel = upper(cLevel)
	if not find([ "L", "M", "Q", "H" ], cLevel) { cLevel = "M" }
	if len(cData) = 0 { return [ 0, [] ] }
	# Capacity of version 40 in byte mode
	nMax = 2953
	if cLevel = "M" { nMax = 2331 }
	if cLevel = "Q" { nMax = 1663 }
	if cLevel = "H" { nMax = 1273 }
	if len(cData) > nMax {
		rptSetError("QR code : the text is too long (" + len(cData) + " bytes, maximum " + nMax + " for level " + cLevel + ")")
		return [ 0, [] ]
	}
	try {
		aResult = qr_generate(cData, "AUTO", cLevel, 1, 0, [ "info" ])
	catch
		rptSetError("QR code : " + cCatchError)
		return [ 0, [] ]
	}
	nSize = $qrmodulecount
	if nSize < 21 { return [ 0, [] ] }
	aRows = []
	for r = 1 to nSize {
		cRow = ""
		for c = 1 to nSize {
			if $qrmodules[r][c] { cRow += "1" else cRow += "0" }
		}
		aRows + cRow
	}
	return [ nSize, aRows ]

# Code 128 (uses the ringbc library, see thirdparty/ringbc)
#------------------------------------------------------------------------------

func rptCode128 cData, cType
	# "CODE128" picks the character set automatically (A, B or C) ; same result as rptCode39
	if len(cData) = 0 { return [ [], 0, "" ] }
	try {
		bc_generate(cData, cType, 1, 10, 0, [ "info" ])
	catch
		rptSetError("Code 128 : " + cCatchError)
		return [ [], 0, "" ]
	}
	if $bcwidth = 0 { return [ [], 0, "" ] }
	return [ rptBarsFromBits($bcflat), $bcwidth, cData ]
