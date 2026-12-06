/*
**	Project : Ring Report Designer
**	File    : libraries/reportlib/fonts.ring
**	Purpose : Font cache and text measuring/wrapping
**
**	All measurements are in layout units (1/10 mm).  Fonts are created using a
**	pixel size equal to their height in layout units, so the same layout is
**	valid for the screen, the preview and the printer (the painter is scaled).
*/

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
