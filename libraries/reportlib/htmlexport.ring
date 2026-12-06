/*
**	Project : Ring Report Designer
**	File    : libraries/reportlib/htmlexport.ring
**	Purpose : HTML and CSV export of a generated report
**
**	HTML : one <div> per page, text is real text (selectable), shapes / lines / images use CSS,
**	cross-tabs are tables, sub-reports are nested blocks ; barcodes, charts and the special
**	shapes are embedded as PNG pictures. The file is self contained (images are embedded).
*/

func rptHtmlEscape cText
	cText = substr(cText, "&", "&amp;")
	cText = substr(cText, "<", "&lt;")
	cText = substr(cText, ">", "&gt;")
	cText = substr(cText, '"', "&quot;")
	return cText

func rptMM nUnits
	# Layout units (1/10 mm) -> CSS millimeters
	return "" + rptRound(nUnits / 10, 2) + "mm"

func rptFileBase64 cPath
	# Base64 text of a file ("" if it cannot be read)
	if not fexists(cPath) { return "" }
	oFile = new qFile() { setFileName(cPath) }
	if not oFile.open_3(1) { return "" }
	cData = oFile.readAll().toBase64().data()
	oFile.close()
	return cData

func rptMimeType cPath
	switch lower(right(cPath, 4)) {
		case ".png"	return "image/png"
		case ".jpg"	return "image/jpeg"
		case "jpeg"	return "image/jpeg"
		case ".gif"	return "image/gif"
		case ".bmp"	return "image/bmp"
		case ".svg"	return "image/svg+xml"
		case "webp"	return "image/webp"
	}
	return "application/octet-stream"

func rptCsvCell cText, cSeparator
	cText = rptStr(cText)
	if substr(cText, cSeparator) > 0 or substr(cText, '"') > 0 or substr(cText, char(10)) > 0 or substr(cText, char(13)) > 0 {
		return '"' + substr(cText, '"', '""') + '"'
	}
	return cText

func rptCsvLine aCells, cSeparator
	cLine = ""
	nLenCells = len(aCells)
	for i = 1 to nLenCells {
		if i > 1 { cLine += cSeparator }
		cLine += rptCsvCell(aCells[i], cSeparator)
	}
	return cLine

class ReportHtmlExporter

	oGen = NULL
	oRenderer = NULL
	oTemplate = NULL
	oFonts = NULL
	aDefs = []
	aOut = []
	lEmbed = true
	nDPI = 150
	aImageCache = []
	cTempPng = ""

	func emit cText
		aOut + cText

	func init oGenerator, oRend, oTpl, oFontObject
		oGen = ref(oGenerator)
		oRenderer = ref(oRend)
		oTemplate = ref(oTpl)
		oFonts = ref(oFontObject)

	func export cFile, nPages, lEmbedImages, nImageDPI
		lEmbed = lEmbedImages
		nDPI = nImageDPI
		aDefs = oGen.aElDefs
		cTempPng = cFile + ".part.png"
		aOut = []
		nW = oTemplate.pageWidth()
		nH = oTemplate.pageHeight()
		emit("<!DOCTYPE html>")
		emit('<html><head><meta charset="utf-8">')
		emit("<title>" + rptHtmlEscape(oTemplate.getValue(:title)) + "</title>")
		emit("<style>")
		emit("@page { size: " + nW + "mm " + nH + "mm; margin: 0 }")
		emit("body { margin: 0; background: #6b7782; font-family: sans-serif }")
		emit(".page { position: relative; background: #fff; width: " + nW + "mm; height: " + nH + "mm; margin: 8mm auto; overflow: hidden; box-shadow: 0 1mm 4mm rgba(0,0,0,.4) }")
		emit(".page * { box-sizing: border-box }")
		emit("@media print { body { background: none } .page { margin: 0; box-shadow: none; page-break-after: always } }")
		emit("</style></head><body>")
		for p = 1 to nPages {
			emit('<div class="page"><div style="position:absolute;left:' + rptMM(rptU(oTemplate.page(:ml))) + ';top:' + rptMM(rptU(oTemplate.page(:mt))) + '">')
			itemsHtml(oGen.pageItems(p))
			emit("</div></div>")
		}
		emit("</body></html>")
		rptWriteText(cFile, list2str(aOut))
		if fexists(cTempPng) { remove(cTempPng) }
		return fexists(cFile)

	# Items
	#--------------------------------------------------------------------------

	func itemsHtml aItems
		for aItem in aItems {
			switch aItem[C_I_TYPE] {
				case C_IT_TEXT		textHtml(aItem)
				case C_IT_LINE		lineHtml(aItem)
				case C_IT_SHAPE		shapeHtml(aItem)
				case C_IT_IMAGE		imageHtml(aItem)
				case C_IT_CROSSTAB	crosstabHtml(aItem)
				case C_IT_SUBREPORT	subreportHtml(aItem)
				else			snapshotHtml(aItem)
			}
		}

	func boxCss x, y, w, h
		return "position:absolute;left:" + rptMM(x) + ";top:" + rptMM(y) + ";width:" + rptMM(w) + ";height:" + rptMM(h) + ";"

	func rotateCss aDef
		if aDef[:rotdeg] = 0 { return "" }
		return "transform:rotate(" + aDef[:rotdeg] + "deg);transform-origin:50% 50%;"

	func opacityCss aDef
		if aDef[:opacity] < 100 { return "opacity:" + (aDef[:opacity] / 100) + ";" }
		return ""

	func fillCss aDef
		# Background of a text / shape / image element
		if aDef[:fill] = "" { return "" }
		if aDef[:fill2] != "" {
			if aDef[:gradient] = "horizontal" {
				return "background:linear-gradient(to right," + aDef[:fill] + "," + aDef[:fill2] + ");"
			}
			return "background:linear-gradient(to bottom," + aDef[:fill] + "," + aDef[:fill2] + ");"
		}
		return "background:" + aDef[:fill] + ";"

	func bordersCss aDef
		# Text and image borders : the letters L T R B
		cBorder = aDef[:border]
		if cBorder = "" or aDef[:bordercolor] = "" { return "" }
		cCss = ""
		cSide = rptMM(aDef[:bwu]) + " solid " + aDef[:bordercolor] + ";"
		if substr(cBorder, "L") > 0 { cCss += "border-left:" + cSide }
		if substr(cBorder, "R") > 0 { cCss += "border-right:" + cSide }
		if substr(cBorder, "T") > 0 { cCss += "border-top:" + cSide }
		if substr(cBorder, "B") > 0 { cCss += "border-bottom:" + cSide }
		return cCss

	func penCss cPen
		switch lower(cPen) {
			case "dash"	return "dashed"
			case "dot"	return "dotted"
			case "dashdot"	return "dashed"
		}
		return "solid"

	func fontCss aDef
		cCss = "font-family:'" + aDef[:fontname] + "',sans-serif;font-size:" + aDef[:fontsize] + "pt;color:" + aDef[:color] + ";"
		if aDef[:bold] { cCss += "font-weight:bold;" }
		if aDef[:italic] { cCss += "font-style:italic;" }
		if aDef[:underline] { cCss += "text-decoration:underline;" }
		return cCss

	func textHtml aItem
		aDef = aDefs[aItem[C_I_EL]]
		x = aItem[C_I_X]
		y = aItem[C_I_Y]
		w = aItem[C_I_W]
		h = aItem[C_I_H]
		if aDef[:rotswap] {
			# the text runs along the height : the frame is turned around the center
			x += floor((w - h) / 2)
			y += floor((h - w) / 2)
			nTmp = w
			w = h
			h = nTmp
		}
		cJustify = "flex-start"
		if aDef[:valign] = "middle" {
			cJustify = "center"
		but aDef[:valign] = "bottom"
			cJustify = "flex-end"
		}
		cAlign = aDef[:align]
		if cAlign != "center" and cAlign != "right" { cAlign = "left" }
		cStyle = boxCss(x, y, w, h) + "overflow:hidden;display:flex;flex-direction:column;justify-content:" + cJustify + ";" +
			 "padding:" + rptMM(aDef[:padu]) + ";text-align:" + cAlign + ";white-space:pre;" +
			 "line-height:" + rptMM(oFonts.lineHeight(aDef[:font])) + ";" +
			 fontCss(aDef) + fillCss(aDef) + bordersCss(aDef) + opacityCss(aDef) + rotateCss(aDef) + dirCss(aDef)
		aLines = aItem[C_I_DATA]
		cText = ""
		if aDef[:rich] {
			# every line is a block of spans, one per font / color change
			for aLine in aLines {
				cText += "<div style='height:" + rptMM(aLine[3]) + ";line-height:" + rptMM(aLine[3]) + "'>"
				for aSeg in aLine[1] {
					aInfo = aSeg[4]
					cSpan = "font-family:'" + aInfo[1] + "',sans-serif;font-size:" + aInfo[2] + "pt;color:" + aSeg[3] + ";"
					if aInfo[3] { cSpan += "font-weight:bold;" else cSpan += "font-weight:normal;" }
					if aInfo[4] { cSpan += "font-style:italic;" else cSpan += "font-style:normal;" }
					if aInfo[5] { cSpan += "text-decoration:underline;" else cSpan += "text-decoration:none;" }
					cText += "<span style=" + '"' + cSpan + '"' + ">" + rptHtmlEscape(aSeg[1]) + "</span>"
				}
				cText += "</div>"
			}
		else
			nLenLines = len(aLines)
			for i = 1 to nLenLines {
				if i > 1 { cText += "<br>" }
				cText += rptHtmlEscape(aLines[i])
			}
		}
		emit('<div style="' + cStyle + '"><div>' + cText + "</div></div>")

	func lineHtml aItem
		aDef = aDefs[aItem[C_I_EL]]
		x = aItem[C_I_X]
		y = aItem[C_I_Y]
		w = aItem[C_I_W]
		h = aItem[C_I_H]
		cColor = aDef[:linecolor]
		cStyleName = penCss(aDef[:pen])
		switch aDef[:style] {
			case "vertical"
				cStyle = boxCss(x, y, 0, h) + "border-left:" + rptMM(aDef[:lwu]) + " " + cStyleName + " " + cColor + ";" + rotateCss(aDef)
				emit('<div style="' + cStyle + '"></div>')
			case "diagonal"
				lineSvg(x, y, w, h, 0, 0, w, h, aDef)
			case "diagonal2"
				lineSvg(x, y, w, h, 0, h, w, 0, aDef)
			else
				cStyle = boxCss(x, y, w, 0) + "border-top:" + rptMM(aDef[:lwu]) + " " + cStyleName + " " + cColor + ";" + rotateCss(aDef)
				emit('<div style="' + cStyle + '"></div>')
		}

	func lineSvg x, y, w, h, x1, y1, x2, y2, aDef
		cDash = ""
		if aDef[:pen] = "dash" {
			cDash = ' stroke-dasharray="' + (aDef[:lwu] * 3) + " " + (aDef[:lwu] * 2) + '"'
		but aDef[:pen] = "dot"
			cDash = ' stroke-dasharray="' + aDef[:lwu] + " " + aDef[:lwu] + '"'
		}
		emit('<svg style="' + boxCss(x, y, w, h) + "overflow:visible;" + rotateCss(aDef) + '" viewBox="0 0 ' + w + " " + h + '">' + '<line x1="' + x1 + '" y1="' + y1 + '" x2="' + x2 + '" y2="' + y2 + '" stroke="' + aDef[:linecolor] + '" stroke-width="' + aDef[:lwu] + '"' + cDash + "/></svg>")

	func shapeHtml aItem
		aDef = aDefs[aItem[C_I_EL]]
		cShape = aDef[:shape]
		if not find([ "rect", "rectangle", "ellipse", "rounded", "pill" ], cShape) {
			snapshotHtml(aItem)
			return
		}
		x = aItem[C_I_X]
		y = aItem[C_I_Y]
		nShadow = aDef[:shadowu]
		w = aItem[C_I_W] - nShadow
		h = aItem[C_I_H] - nShadow
		cRadius = ""
		switch cShape {
			case "ellipse"	cRadius = "border-radius:50%;"
			case "rounded"	cRadius = "border-radius:" + rptMM(aDef[:ru]) + ";"
			case "pill"	cRadius = "border-radius:9999px;"
		}
		cBorder = ""
		if aDef[:bordercolor] != "" { cBorder = "border:" + rptMM(aDef[:bwu]) + " " + penCss(aDef[:pen]) + " " + aDef[:bordercolor] + ";" }
		cShadow = ""
		if nShadow > 0 { cShadow = "box-shadow:" + rptMM(nShadow) + " " + rptMM(nShadow) + " 0 rgba(0,0,0,.18);" }
		xv = aItem[C_I_DATA]
		cInner = ""
		cFill = fillCss(aDef)
		if isnumber(xv) {
			# data bar : the track with the filled part inside
			cFill = "background:" + aDef[:trackcolor] + ";"
			cInner = '<div style="width:' + rptClamp(xv, 0, 100) + '%;height:100%;' + fillCss(aDef) + '"></div>'
		}
		cStyle = boxCss(x, y, w, h) + cRadius + cBorder + cShadow + cFill + "overflow:hidden;" + opacityCss(aDef) + rotateCss(aDef)
		emit('<div style="' + cStyle + '">' + cInner + "</div>")

	func imageHtml aItem
		aDef = aDefs[aItem[C_I_EL]]
		cPath = aItem[C_I_DATA]
		cRadius = ""
		if aDef[:clip] = "ellipse" {
			cRadius = "border-radius:50%;"
		but aDef[:clip] = "rounded"
			cRadius = "border-radius:" + rptMM(aDef[:ru]) + ";"
		}
		cFit = "contain"
		switch aDef[:fit] {
			case "stretch"	cFit = "fill"
			case "cover"	cFit = "cover"
			case "center"	cFit = "none"
		}
		cStyle = boxCss(aItem[C_I_X], aItem[C_I_Y], aItem[C_I_W], aItem[C_I_H]) + "overflow:hidden;" + cRadius +
			 fillCss(aDef) + bordersCss(aDef) + opacityCss(aDef) + rotateCss(aDef)
		cSrc = imageSource(cPath, aItem[C_I_W], aItem[C_I_H])
		cImg = ""
		if cSrc != "" { cImg = '<img src="' + cSrc + '" style="width:100%;height:100%;object-fit:' + cFit + ';display:block">' }
		emit('<div style="' + cStyle + '">' + cImg + "</div>")

	func imageSource cPath, nW, nH
		# The picture as a data URI : big pictures are reduced to the size they are shown at (nDPI)
		if cPath = "" or not fexists(cPath) { return "" }
		if not lEmbed { return "file:///" + substr(cPath, "\", "/") }
		nTargetW = rptMax(floor(nW * nDPI / 254), 1)
		nTargetH = rptMax(floor(nH * nDPI / 254), 1)
		cKey = cPath + "|" + nTargetW + "|" + nTargetH
		nPos = find(aImageCache, cKey, 1)
		if nPos > 0 { return aImageCache[nPos][2] }
		cSrc = ""
		cMime = rptMimeType(cPath)
		oPix = new qPixmap(cPath)
		if oPix.isNull() {
			cData = rptFileBase64(cPath)
		else
			if oPix.width() > nTargetW and oPix.height() > nTargetH {
				# keep both sides at least as big as the target (all the fit modes still look sharp)
				if nTargetW * oPix.height() > nTargetH * oPix.width() {
					oPix = oPix.scaledToWidth(nTargetW, 1)
				else
					oPix = oPix.scaledToHeight(nTargetH, 1)
				}
				if cMime = "image/jpeg" {
					oPix.save(cTempPng, "JPG", 90)
				else
					oPix.save(cTempPng, "PNG", 10)
					cMime = "image/png"
				}
				cData = rptFileBase64(cTempPng)
			else
				cData = rptFileBase64(cPath)
			}
		}
		if cData != "" { cSrc = "data:" + cMime + ";base64," + cData }
		aImageCache + [ cKey, cSrc ]
		return cSrc

	func snapshotHtml aItem
		# Barcodes, charts and the special shapes : the item is drawn on a picture
		aDef = aDefs[aItem[C_I_EL]]
		nScale = nDPI / 254
		nPixW = rptMax(floor(aItem[C_I_W] * nScale), 1)
		nPixH = rptMax(floor(aItem[C_I_H] * nScale), 1)
		oPix = new qPixmap2(nPixW, nPixH)
		oPix.fill(rptQColorAlpha("#ffffff", 0))
		oPainter = new qPainter()
		oPainter.begin(oPix)
		oPainter.setRenderHint(1, true)
		oPainter.setRenderHint(2, true)
		oPainter.setRenderHint(4, true)
		oPainter.scale(nScale, nScale)
		aCopy = aItem
		aCopy[C_I_X] = 0
		aCopy[C_I_Y] = 0
		oRenderer.drawPlainItem(oPainter, aCopy)
		oPainter.endPaint()
		oPix.save(cTempPng, "PNG", 10)
		cData = rptFileBase64(cTempPng)
		if cData = "" { return }
		cStyle = boxCss(aItem[C_I_X], aItem[C_I_Y], aItem[C_I_W], aItem[C_I_H]) + rotateCss(aDef)
		emit('<img src="data:image/png;base64,' + cData + '" style="' + cStyle + '">')

	func subreportHtml aItem
		if aItem[C_I_DATA][3] { return }
		aDef = aDefs[aItem[C_I_EL]]
		emit('<div style="' + boxCss(aItem[C_I_X], aItem[C_I_Y], aItem[C_I_W], aItem[C_I_H]) + "overflow:hidden;" + rotateCss(aDef) + '">')
		itemsHtml(aItem[C_I_DATA][1])
		emit("</div>")

	func crosstabHtml aItem
		aDef = aDefs[aItem[C_I_EL]]
		aCols = aItem[C_I_DATA][1]
		aRows = aItem[C_I_DATA][2]
		aMatrix = aItem[C_I_DATA][3]
		aRowTot = aItem[C_I_DATA][4]
		aColTot = aItem[C_I_DATA][5]
		nGrand = aItem[C_I_DATA][6]
		nCols = len(aCols)
		nRows = len(aRows)
		nLines = 1 + nRows + aDef[:coltotals]
		nRowH = aDef[:rowhu]
		if not aDef[:grow] { nRowH = rptMin(nRowH, floor(aItem[C_I_H] / nLines)) }
		nMin = 0
		nMax = 0
		lFirst = true
		for aLine in aMatrix {
			for v in aLine {
				if isnumber(v) {
					if lFirst { nMin = v  nMax = v  lFirst = false }
					if v < nMin { nMin = v }
					if v > nMax { nMax = v }
				}
			}
		}
		cFont = "font-family:'" + aDef[:fontname] + "',sans-serif;font-size:" + aDef[:fontsize] + "pt;"
		cBorder = ""
		if aDef[:bordercolor] != "" { cBorder = "border:" + rptMM(aDef[:bwu]) + " solid " + aDef[:bordercolor] + ";" }
		emit('<table style="' + boxCss(aItem[C_I_X], aItem[C_I_Y], aItem[C_I_W], nRowH * nLines) + cFont + cBorder + "border-collapse:collapse;table-layout:fixed;" + dirCss(aDef) + rotateCss(aDef) + '">')
		emit("<colgroup><col style='width:" + rptMM(aDef[:labelwu]) + "'></colgroup>")
		# header
		cHead = "background:" + aDef[:headfill] + ";color:" + aDef[:headcolor] + ";font-weight:bold;"
		cRow = "<tr style='height:" + rptMM(nRowH) + "'>" + crosstabCell(aDef[:cornertext], cHead, aDef, "left")
		for cLabel in aCols { cRow += crosstabCell(cLabel, cHead, aDef, "right") }
		if aDef[:rowtotals] { cRow += crosstabCell(aDef[:totallabel], cHead, aDef, "right") }
		emit(cRow + "</tr>")
		# rows
		for r = 1 to nRows {
			cZebra = ""
			if aDef[:zebra] and r % 2 = 0 { cZebra = "background:" + aDef[:zebrafill] + ";" }
			cRow = "<tr style='height:" + rptMM(nRowH) + "'>"
			cRow += crosstabCell(aRows[r], "background:" + aDef[:labelfill] + ";color:" + aDef[:labelcolor] + ";font-weight:bold;", aDef, "left")
			for c = 1 to nCols {
				v = aMatrix[r][c]
				cFill = cZebra
				if aDef[:heat] and isnumber(v) and nMax > nMin {
					cFill = "background:" + oRenderer.mixColor("#ffffff", aDef[:heatcolor], 0.12 + 0.78 * (v - nMin) / (nMax - nMin)) + ";"
				}
				if isnumber(v) { cText = oRenderer.chartFmt(aDef, v) else cText = aDef[:empty] }
				cRow += crosstabCell(cText, cFill + "color:" + aDef[:textcolor] + ";", aDef, "right")
			}
			cTot = "background:" + aDef[:totalfill] + ";color:" + aDef[:labelcolor] + ";font-weight:bold;"
			if aDef[:rowtotals] { cRow += crosstabCell(oRenderer.chartFmt(aDef, aRowTot[r]), cTot, aDef, "right") }
			emit(cRow + "</tr>")
		}
		# total row
		if aDef[:coltotals] {
			cTot = "background:" + aDef[:totalfill] + ";color:" + aDef[:labelcolor] + ";font-weight:bold;"
			cRow = "<tr style='height:" + rptMM(nRowH) + "'>" + crosstabCell(aDef[:totallabel], cTot, aDef, "left")
			for c = 1 to nCols { cRow += crosstabCell(oRenderer.chartFmt(aDef, aColTot[c]), cTot, aDef, "right") }
			if aDef[:rowtotals] { cRow += crosstabCell(oRenderer.chartFmt(aDef, nGrand), cTot, aDef, "right") }
			emit(cRow + "</tr>")
		}
		emit("</table>")

	func dirCss aDef
		# Right to left text and tables
		if rptGet(aDef, "rtl", false) { return "direction:rtl;" }
		return ""

	func crosstabCell cText, cStyle, aDef, cAlign
		if aDef[:rtl] and cAlign = "left" { cAlign = "right" }
		return "<td style='" + cStyle + "text-align:" + cAlign + ";padding:0 1.5mm;border:1px solid " + aDef[:gridcolor] +
			";overflow:hidden;white-space:nowrap;text-overflow:ellipsis'>" + rptHtmlEscape(rptStr(cText)) + "</td>"
