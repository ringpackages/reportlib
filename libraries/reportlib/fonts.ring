/*
**	Project : Ring Report Designer
**	File    : libraries/reportlib/fonts.ring
**	Purpose : Font cache and text measuring/wrapping
**
**	All measurements are in layout units (1/10 mm).  Fonts are created using a
**	pixel size equal to their height in layout units, so the same layout is
**	valid for the screen, the preview and the printer (the painter is scaled).
*/

$aRptBidiCache = []		# [ text, [ text, runs ] ] : the directional runs of the texts already analysed

func rptFontPx nPoints
	# Font size in points -> pixel size in layout units
	return rptMax( floor( nPoints * C_RPT_PT2UNIT + 0.5 ), 1 )

func rptSplitLines cText
	# Split text to lines (keeps the empty lines)
	cText = substr(cText, char(13) + char(10), char(10))
	cText = substr(cText, char(13), char(10))
	aLines = []
	nStart = 1
	nLen = len(cText)
	for i = 1 to nLen {
		if cText[i] = char(10) {
			aLines + substr(cText, nStart, i - nStart)
			nStart = i + 1
		}
	}
	aLines + substr(cText, nStart, nLen - nStart + 1)
	return aLines

func rptUtf8Chars cText
	# Split a string to UTF-8 characters
	aChars = []
	nLen = len(cText)
	i = 1
	while i <= nLen {
		nByte = ascii(cText[i])
		nSize = 1
		if nByte >= 240 { nSize = 4 elseif nByte >= 224 nSize = 3 elseif nByte >= 192 nSize = 2 }
		aChars + substr(cText, i, nSize)
		i += nSize
	}
	return aChars


# Right to left text : the directional runs
#-----------------------------------------------------------------------------
# A printer, a PDF file and the preview window draw the text as pieces (runs) and Qt does not put
# the pieces of a line that mixes Arabic with numbers or Latin words in the right order (the space and
# the colon of "Invoice : INV-2026" or the dash of "List - Price" go to the wrong place). The renderer
# draws every run with its own drawText instead, in the order of the Unicode bidirectional algorithm
# (a simplified one : the paragraph is right to left, the runs are Arabic/Hebrew, numbers, Latin words).

func rptBidiType nCode
	# The bidirectional type of a character : 1 Arabic/Hebrew letter, 2 Latin letter, 3 European digit,
	# 4 Arabic digit, 5 + -, 6 , . / :, 7 % $ #, 8 combining mark, 0 neutral (space, punctuation ...)
	if nCode < 128 {
		if ( nCode >= 65 and nCode <= 90 ) or ( nCode >= 97 and nCode <= 122 ) { return 2 }
		if nCode >= 48 and nCode <= 57 { return 3 }
		switch nCode {
			case 43		return 5
			case 45		return 5
			case 44		return 6
			case 46		return 6
			case 47		return 6
			case 58		return 6
			case 35		return 7
			case 36		return 7
			case 37		return 7
		}
		return 0
	}
	if nCode >= 1632 and nCode <= 1641 { return 4 }			# U+0660-0669 Arabic-Indic digits
	if nCode = 1642 { return 7 }					# U+066A Arabic percent sign
	if nCode = 1643 or nCode = 1644 { return 4 }			# U+066B U+066C Arabic separators
	if nCode = 1548 { return 6 }					# U+060C Arabic comma
	if nCode >= 1776 and nCode <= 1785 { return 3 }			# U+06F0-06F9 extended Arabic-Indic digits
	if ( nCode >= 1611 and nCode <= 1631 ) or nCode = 1648 { return 8 }	# Arabic diacritics
	if nCode >= 1425 and nCode <= 2303 { return 1 }			# Hebrew, Arabic, Syriac, Thaana ...
	if ( nCode >= 64285 and nCode <= 65023 ) or ( nCode >= 65136 and nCode <= 65279 ) { return 1 }
	if ( nCode >= 192 and nCode <= 687 and nCode != 215 and nCode != 247 ) or ( nCode >= 880 and nCode <= 1423 ) { return 2 }
	if nCode = 8206 { return 2 }
	if nCode = 8207 { return 1 }
	if nCode = 8364 or nCode = 163 or nCode = 176 { return 7 }
	return 0

func rptBidiMirror cChar
	# The mirrored character of a bracket (a neutral run of a right to left text is drawn reversed, from left to right)
	switch cChar {
		case "("	return ")"
		case ")"	return "("
		case "["	return "]"
		case "]"	return "["
		case "{"	return "}"
		case "}"	return "{"
		case "<"	return ">"
		case ">"	return "<"
		case char(194) + char(171)	return char(194) + char(187)
		case char(194) + char(187)	return char(194) + char(171)
	}
	return cChar

func rptBidiRuns cText
	# Returns [ [ text, kind ] ... ] in the logical order of the text : kind 1 = right to left run (Arabic, Hebrew
	# and the punctuation between their words), kind 2 = left to right run (numbers, Latin words), kind 3 = neutral
	# characters (spaces, punctuation) between runs, already reversed and mirrored to be drawn from left to right
	aCached = $aRptBidiCache[cText]		# the keys of a list are not case sensitive : the text is checked
	if islist(aCached) and aCached[1] = cText { return aCached[2] }
	aChars = rptUtf8Chars(cText)
	nChars = len(aChars)
	aType = []
	for cChar in aChars {
		nBytes = len(cChar)
		nCode = ascii(cChar[1])
		if nBytes = 2 { nCode = (nCode - 192) * 64 + ascii(cChar[2]) - 128 }
		if nBytes = 3 { nCode = (nCode - 224) * 4096 + (ascii(cChar[2]) - 128) * 64 + ascii(cChar[3]) - 128 }
		aType + rptBidiType(nCode)
	}
	# W1 : a combining mark has the type of the character before it
	for i = 1 to nChars {
		if aType[i] = 8 {
			if i > 1 { aType[i] = aType[i - 1] else aType[i] = 0 }
		}
	}
	# W2 : a digit after an Arabic letter is an Arabic digit
	nStrong = 0
	for i = 1 to nChars {
		if aType[i] = 1 or aType[i] = 2 { nStrong = aType[i] }
		if aType[i] = 3 and nStrong = 1 { aType[i] = 4 }
	}
	# W4 : a separator between two numbers of the same kind belongs to them
	for i = 2 to nChars - 1 {
		if aType[i] = 5 and aType[i - 1] = 3 and aType[i + 1] = 3 { aType[i] = 3 }
		if aType[i] = 6 and ( aType[i - 1] = 3 or aType[i - 1] = 4 ) and aType[i + 1] = aType[i - 1] { aType[i] = aType[i - 1] }
	}
	# W5 : the signs (% $ #) next to a European digit belong to the number
	for i = 1 to nChars {
		if aType[i] = 7 {
			j = i
			while j <= nChars and aType[j] = 7 { j++ }
			if ( i > 1 and aType[i - 1] = 3 ) or ( j <= nChars and aType[j] = 3 ) {
				for k = i to j - 1 { aType[k] = 3 }
			}
		}
	}
	# W6 : the other separators and signs are neutral ; W7 : a European digit after a Latin letter is Latin
	nStrong = 0
	for i = 1 to nChars {
		if aType[i] = 5 or aType[i] = 6 or aType[i] = 7 { aType[i] = 0 }
		if aType[i] = 1 or aType[i] = 2 { nStrong = aType[i] }
		if aType[i] = 3 and nStrong = 2 { aType[i] = 2 }
	}
	# N1 / N2 : a neutral between two characters of the same direction takes it, else the paragraph direction (right to left)
	aLevel = []
	for i = 1 to nChars {
		if aType[i] = 2 or aType[i] = 3 or aType[i] = 4 { aLevel + 2 else aLevel + 1 }
	}
	i = 1
	while i <= nChars {
		if aType[i] != 0 { i++ loop }
		j = i
		while j <= nChars and aType[j] = 0 { j++ }
		nBefore = 1
		if i > 1 and aType[i - 1] = 2 { nBefore = 2 }
		nAfter = 1
		if j <= nChars and aType[j] = 2 { nAfter = 2 }
		if nBefore = 2 and nAfter = 2 {
			for k = i to j - 1 { aLevel[k] = 2 }
		}
		i = j
	}
	# The neutral characters at the two ends of a right to left run are separate runs (kind 3) : a preview
	# window draws the pieces of a text without the paragraph direction and would move them to the wrong end
	aKind = aLevel
	i = 1
	while i <= nChars {
		if aLevel[i] != 1 { i++ loop }
		j = i
		while j <= nChars and aLevel[j] = 1 { j++ }
		nFirst = 0
		nLast = 0
		for k = i to j - 1 {
			if aType[k] != 0 {
				if nFirst = 0 { nFirst = k }
				nLast = k
			}
		}
		if nFirst = 0 {
			for k = i to j - 1 { aKind[k] = 3 }
		else
			for k = i to nFirst - 1 { aKind[k] = 3 }
			for k = nLast + 1 to j - 1 { aKind[k] = 3 }
		}
		i = j
	}
	aRuns = []
	i = 1
	while i <= nChars {
		j = i
		cRun = ""
		while j <= nChars and aKind[j] = aKind[i] {
			if aKind[i] = 3 { cRun = rptBidiMirror(aChars[j]) + cRun else cRun += aChars[j] }
			j++
		}
		aRuns + [ cRun, aKind[i] ]
		i = j
	}
	$aRptBidiCache + [ cText, [ cText, aRuns ] ]
	return aRuns

class ReportFonts

	aKeys = []
	aFonts = []
	aMetrics = []
	aSpace = []

	func fontIndex cFamily, nPx, lBold, lItalic, lUnderline
		cKey = cFamily + "|" + nPx + "|" + lBold + "|" + lItalic + "|" + lUnderline
		nPos = find(aKeys, cKey)
		if nPos > 0 { return nPos }
		oFont = new qFont(cFamily, 10, -1, 0)
		oFont.setPixelSize(nPx)
		if lBold { oFont.setBold(true) }
		if lItalic { oFont.setItalic(true) }
		if lUnderline { oFont.setUnderline(true) }
		aKeys + cKey
		aFonts + oFont
		oMetrics = new qFontMetrics(oFont)
		aMetrics + oMetrics
		aSpace + oMetrics.horizontalAdvance(" ", -1)
		return len(aKeys)

	func qfont nIdx
		return aFonts[nIdx]

	func ascent nIdx
		return aMetrics[nIdx].ascent()

	func lineHeight nIdx
		return aMetrics[nIdx].height()

	func textWidth nIdx, cText
		if cText = "" { return 0 }
		return aMetrics[nIdx].horizontalAdvance(cText, -1)


	func bidiWidth nIdx, cText
		# The width of a right to left line (the sum of its runs)
		if cText = "" { return 0 }
		if substr(cText, char(226) + char(128)) > 0 { return textWidth(nIdx, cText) }
		nWidth = 0
		for aRun in rptBidiRuns(cText) { nWidth += textWidth(nIdx, aRun[1]) }
		return nWidth

	func hasRtlText cText
		# True when the text has Arabic or Hebrew letters (UTF-8 lead bytes D6-DB)
		nBytes = len(cText)
		for i = 1 to nBytes {
			nByte = ascii(cText[i])
			if nByte >= 214 and nByte <= 219 { return true }
		}
		return false

	func drawBidi oPainter, nIdx, x, y, cText, nBaseDir
		# Draws a right to left line run by run, the runs from left to right in the visual order
		# (nBaseDir = the layout direction of the painter, restored at the end)
		if cText = "" { return }
		if substr(cText, char(226) + char(128)) > 0 {
			oPainter.drawText(x, y, cText)	# the text has its own direction marks (design mode)
			return
		}
		aRuns = rptBidiRuns(cText)
		nRuns = len(aRuns)
		for i = nRuns to 1 step -1 {
			if aRuns[i][2] = 1 { oPainter.setLayoutDirection(1) else oPainter.setLayoutDirection(0) }
			oPainter.drawText(x, y, aRuns[i][1])
			x += textWidth(nIdx, aRuns[i][1])
		}
		oPainter.setLayoutDirection(nBaseDir)

	func wrap nIdx, cText, nWidth, lWrap
		# Returns the list of lines that fit in nWidth
		aOut = []
		for cPara in rptSplitLines(cText) {
			if not lWrap or textWidth(nIdx, cPara) <= nWidth {
				aOut + cPara
				loop
			}
			wrapParagraph(nIdx, cPara, nWidth, aOut)
		}
		return aOut

	func wrapParagraph nIdx, cPara, nWidth, aOut
		cLine = ""
		nLineW = 0
		nSpaceW = aSpace[nIdx]
		for cWord in rptSplit(cPara, " ") {
			nWordW = textWidth(nIdx, cWord)
			if cLine = "" {
				if nWordW <= nWidth {
					cLine = cWord
					nLineW = nWordW
				else
					breakWord(nIdx, cWord, nWidth, aOut)
					cLine = aOut[len(aOut)]
					del(aOut, len(aOut))
					nLineW = textWidth(nIdx, cLine)
				}
			elseif nLineW + nSpaceW + nWordW <= nWidth
				cLine += " " + cWord
				nLineW += nSpaceW + nWordW
			else
				aOut + cLine
				if nWordW <= nWidth {
					cLine = cWord
					nLineW = nWordW
				else
					breakWord(nIdx, cWord, nWidth, aOut)
					cLine = aOut[len(aOut)]
					del(aOut, len(aOut))
					nLineW = textWidth(nIdx, cLine)
				}
			}
		}
		aOut + cLine

	func breakWord nIdx, cWord, nWidth, aOut
		# A single word wider than the line : split it between characters
		cPart = ""
		for cChar in rptUtf8Chars(cWord) {
			if cPart != "" and textWidth(nIdx, cPart + cChar) > nWidth {
				aOut + cPart
				cPart = cChar
			else
				cPart += cChar
			}
		}
		aOut + cPart
