/*
**	Project : Ring Report Designer
**	File    : libraries/reportlib/richtext.ring
**	Purpose : Rich text (mixed fonts inside one text element)
**
**	Markup (a small HTML subset) :  <b> <i> <u> <br>  <big> <small>
**	  <font color="#c62828" size="14" face="Georgia"> ... </font>   (size in points)
**	  entities : &lt; &gt; &amp; &nbsp;   (a literal < must be written &lt;)
**
**	rptRichLayout() returns the lines : [ segments, width, height, ascent ]
**	a segment is [ text, font index, color, style ]  and a style [ face, size, bold, italic, underline ]
*/

func rptCharPos cText, cChar, nFrom
	# Position of the first cChar at or after nFrom (0 when missing)
	nLenText = len(cText)
	for k = nFrom to nLenText {
		if cText[k] = cChar { return k }
	}
	return 0

func rptRichEscape cText
	cText = substr(cText, "&", "&amp;")
	cText = substr(cText, "<", "&lt;")
	cText = substr(cText, ">", "&gt;")
	return cText

func rptRichUnescape cText
	cText = substr(cText, "&lt;", "<")
	cText = substr(cText, "&gt;", ">")
	cText = substr(cText, "&nbsp;", " ")
	cText = substr(cText, "&quot;", '"')
	cText = substr(cText, "&amp;", "&")
	return cText

func rptRichAttr cTag, cName
	# Value of name="value" (or name=value) in a tag text, "" when missing
	nPos = substr(lower(cTag), lower(cName) + "=")
	if nPos = 0 { return "" }
	cRest = trim(substr(cTag, nPos + len(cName) + 1))
	if cRest = "" { return "" }
	cQuote = left(cRest, 1)
	if cQuote = '"' or cQuote = "'" {
		cRest = substr(cRest, 2)
		nEnd = substr(cRest, cQuote)
		if nEnd = 0 { return cRest }
		return left(cRest, nEnd - 1)
	}
	nEnd = substr(cRest, " ")
	if nEnd = 0 { return cRest }
	return left(cRest, nEnd - 1)

func rptRichTokens oFonts, cMarkup, aDef
	# Tokens : [ text, font index, color, kind (0 word, 1 spaces, 2 new line), style, width ]
	aTokens = []
	# Style stack : [ tag name, [ face, size, bold, italic, underline, color ] ]
	aStack = [ [ "", [ aDef[:fontname], aDef[:fontsize], aDef[:bold], aDef[:italic], aDef[:underline], aDef[:color] ] ] ]
	nLen = len(cMarkup)
	i = 1
	cRun = ""
	while i <= nLen {
		c = cMarkup[i]
		nClose = 0
		if c = "<" { nClose = rptCharPos(cMarkup, ">", i) }
		if c = "<" and nClose > i {
			rptRichText(oFonts, aTokens, cRun, aStack[len(aStack)][2])
			cRun = ""
			cTag = trim(substr(cMarkup, i + 1, nClose - i - 1))
			rptRichTag(aTokens, aStack, cTag, oFonts)
			i = nClose + 1
		else
			cRun += c
			i++
		}
	}
	rptRichText(oFonts, aTokens, cRun, aStack[len(aStack)][2])
	return aTokens

func rptRichTag aTokens, aStack, cTag, oFonts
	cLower = lower(cTag)
	if right(cLower, 1) = "/" { cLower = trim(left(cLower, len(cLower) - 1)) }
	cName = cLower
	nSpace = substr(cLower, " ")
	if nSpace > 0 { cName = left(cLower, nSpace - 1) }
	if cName = "br" {
		aTokens + [ "", 0, "", 2, [], 0 ]
		return
	}
	if left(cName, 1) = "/" {
		# closing tag : pop the last matching one
		cWanted = substr(cName, 2)
		if cWanted = "strong" { cWanted = "b" }
		if cWanted = "em" { cWanted = "i" }
		nLenStack = len(aStack)
		for k = nLenStack to 2 step -1 {
			if aStack[k][1] = cWanted {
				del(aStack, k)
				exit
			}
		}
		return
	}
	aStyle = aStack[len(aStack)][2]
	aNew = [ aStyle[1], aStyle[2], aStyle[3], aStyle[4], aStyle[5], aStyle[6] ]
	switch cName {
		case "b"	aNew[3] = 1
		case "strong"	aNew[3] = 1
				cName = "b"
		case "i"	aNew[4] = 1
		case "em"	aNew[4] = 1
				cName = "i"
		case "u"	aNew[5] = 1
		case "big"	aNew[2] = aStyle[2] + 2
		case "small"	aNew[2] = rptMax(aStyle[2] - 2, 4)
		case "font"
			cValue = rptRichAttr(cTag, "color")
			if cValue != "" { aNew[6] = cValue }
			cValue = rptRichAttr(cTag, "size")
			if cValue != "" and rptNum(cValue) > 0 { aNew[2] = rptNum(cValue) }
			cValue = rptRichAttr(cTag, "face")
			if cValue != "" { aNew[1] = cValue }
		else
			return		# unknown tag : ignored
	}
	aStack + [ cName, aNew ]

func rptRichText oFonts, aTokens, cRun, aStyle
	# Splits a run of text in words, spaces and new lines
	if cRun = "" { return }
	cRun = rptRichUnescape(cRun)
	nFont = oFonts.fontIndex(aStyle[1], rptFontPx(aStyle[2]), aStyle[3], aStyle[4], aStyle[5])
	aInfo = [ aStyle[1], aStyle[2], aStyle[3], aStyle[4], aStyle[5] ]
	cWord = ""
	cSpaces = ""
	nLenRun = len(cRun)
	for k = 1 to nLenRun {
		c = cRun[k]
		if c = char(13) { loop }
		if c = char(10) or c = " " or c = char(9) {
			if cWord != "" {
				aTokens + [ cWord, nFont, aStyle[6], 0, aInfo, oFonts.textWidth(nFont, cWord) ]
				cWord = ""
			}
			if c = char(10) {
				if cSpaces != "" {
					aTokens + [ cSpaces, nFont, aStyle[6], 1, aInfo, oFonts.textWidth(nFont, cSpaces) ]
					cSpaces = ""
				}
				aTokens + [ "", 0, "", 2, [], 0 ]
			else
				if c = char(9) { cSpaces += "    " else cSpaces += " " }
			}
		else
			if cSpaces != "" {
				aTokens + [ cSpaces, nFont, aStyle[6], 1, aInfo, oFonts.textWidth(nFont, cSpaces) ]
				cSpaces = ""
			}
			cWord += c
		}
	}
	if cWord != "" { aTokens + [ cWord, nFont, aStyle[6], 0, aInfo, oFonts.textWidth(nFont, cWord) ] }
	if cSpaces != "" { aTokens + [ cSpaces, nFont, aStyle[6], 1, aInfo, oFonts.textWidth(nFont, cSpaces) ] }

func rptRichLine oFonts, aTokens, aDef
	# A finished line : merges the neighbours that share a font and a color
	nTokenCount = len(aTokens)
	while nTokenCount > 0 and aTokens[nTokenCount][4] = 1 {
		del(aTokens, nTokenCount)
		nTokenCount--
	}
	aSegs = []
	nHeight = 0
	nAscent = 0
	for aTok in aTokens {
		if len(aSegs) > 0 and aSegs[len(aSegs)][2] = aTok[2] and aSegs[len(aSegs)][3] = aTok[3] {
			aSegs[len(aSegs)][1] = aSegs[len(aSegs)][1] + aTok[1]
		else
			aSegs + [ aTok[1], aTok[2], aTok[3], aTok[5] ]
		}
		nHeight = rptMax(nHeight, oFonts.lineHeight(aTok[2]))
		nAscent = rptMax(nAscent, oFonts.ascent(aTok[2]))
	}
	if len(aSegs) = 0 {
		nHeight = oFonts.lineHeight(aDef[:font])
		nAscent = oFonts.ascent(aDef[:font])
	}
	nWidth = 0
	for aSeg in aSegs { nWidth += oFonts.textWidth(aSeg[2], aSeg[1]) }
	return [ aSegs, nWidth, nHeight, nAscent ]

func rptRichLayout oFonts, cMarkup, aDef, nWidth
	# The lines of a rich text that fit in nWidth (no wrapping when aDef[:wrap] is false)
	aTokens = rptRichTokens(oFonts, cMarkup, aDef)
	aLines = []
	aCur = []
	nX = 0
	lSoft = false
	for aTok in aTokens {
		nKind = aTok[4]
		if nKind = 2 {
			aLines + rptRichLine(oFonts, aCur, aDef)
			aCur = []
			nX = 0
			lSoft = false
			loop
		}
		if nKind = 1 and lSoft and len(aCur) = 0 { loop }
		if nKind = 0 and aDef[:wrap] and len(aCur) > 0 and nX + aTok[6] > nWidth {
			aLines + rptRichLine(oFonts, aCur, aDef)
			aCur = []
			nX = 0
			lSoft = true
		}
		aCur + aTok
		nX += aTok[6]
	}
	aLines + rptRichLine(oFonts, aCur, aDef)
	return aLines
