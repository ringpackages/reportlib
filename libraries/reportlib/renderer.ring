/*
**	Project : Ring Report Designer
**	File    : libraries/reportlib/renderer.ring
**	Purpose : Draw display items using QPainter
**
**	The same renderer draws the designer canvas, the preview, the printer and the
**	PDF/image output.  The caller prepares the painter (translation and scale) so
**	that one painter unit = 1/10 mm.
*/

class ReportRenderer from ReportCrosstabPainter

	oFonts     = NULL
	aDefs      = []		# element definitions (from the generator)
	cBaseDir   = ""

	aPenKeys   = []
	aPens      = []
	aBrushKeys = []
	aBrushes   = []
	aPixKeys   = []
	aPixmaps   = []
	aQRKeys    = []
	aQRMatrices = []

	func init oFontsObject
		oFonts = ref(oFontsObject)

	func setElements aElementDefs
		aDefs = aElementDefs

	func clearCaches
		aPixKeys = []
		aPixmaps = []

	# Cached drawing tools
	#--------------------------------------------------------------------------

	func pen cColor, nWidth, nStyle
		cKey = cColor + "|" + nWidth + "|" + nStyle
		nPos = find(aPenKeys, cKey)
		if nPos > 0 { return aPens[nPos] }
		oPen = new qPen()
		oPen.setColor(rptQColor(cColor))
		oPen.setWidth(nWidth)
		oPen.setStyle(nStyle)
		aPenKeys + cKey
		aPens + oPen
		return oPen

	func brush cColor
		cKey = cColor
		nPos = find(aBrushKeys, cKey)
		if nPos > 0 { return aBrushes[nPos] }
		oBrush = new qBrush()
		oBrush.setStyle(1)
		oBrush.setColor(rptQColor(cColor))
		aBrushKeys + cKey
		aBrushes + oBrush
		return oBrush

	func noBrush
		return brush("#NONE")

	func penStyle cPen
		switch lower(cPen) {
			case "dash"	return 2
			case "dot"	return 3
			case "dashdot"	return 4
		}
		return 1

	# Drawing
	#--------------------------------------------------------------------------

	func drawItems oPainter, aItems
		for aItem in aItems { drawItem(oPainter, aItem) }

	func drawItem oPainter, aItem
		nRot = 0
		# Text rotates itself (see drawText) ; the other items are drawn in a rotated frame
		if aItem[C_I_TYPE] != C_IT_TEXT { nRot = aDefs[aItem[C_I_EL]][:rotdeg] }
		if nRot = 0 {
			drawPlainItem(oPainter, aItem)
			return
		}
		x = aItem[C_I_X]
		y = aItem[C_I_Y]
		w = aItem[C_I_W]
		h = aItem[C_I_H]
		oPainter.save()
		oPainter.translate(x + floor(w / 2), y + floor(h / 2))
		oPainter.rotate(nRot)
		if aDefs[aItem[C_I_EL]][:rotswap] {
			nTmp = w
			w = h
			h = nTmp
		}
		aRotated = aItem
		aRotated[C_I_X] = 0 - floor(w / 2)
		aRotated[C_I_Y] = 0 - floor(h / 2)
		aRotated[C_I_W] = w
		aRotated[C_I_H] = h
		drawPlainItem(oPainter, aRotated)
		oPainter.restore()

	func drawPlainItem oPainter, aItem
		switch aItem[C_I_TYPE] {
			case C_IT_TEXT	drawText(oPainter, aItem)
			case C_IT_LINE	drawLine(oPainter, aItem)
			case C_IT_SHAPE	drawShape(oPainter, aItem)
			case C_IT_IMAGE	drawImage(oPainter, aItem)
			case C_IT_BARCODE	drawBarcode(oPainter, aItem)
			case C_IT_CHART	drawChart(oPainter, aItem)
			case C_IT_CROSSTAB	drawCrosstab(oPainter, aItem)
			case C_IT_SUBREPORT	drawSubreport(oPainter, aItem)
		}

	func drawSubreport oPainter, aItem
		x = aItem[C_I_X]
		y = aItem[C_I_Y]
		w = aItem[C_I_W]
		h = aItem[C_I_H]
		oPainter.save()
		oPainter.setClipRect(x, y, w, h, 1)
		if aItem[C_I_DATA][3] {
			# Designer placeholder
			fillBox(oPainter, x, y, w, h, "#f3f6f9")
			oPainter.setPen(pen("#90a4ae", 2, 2))
			setNoBrush(oPainter)
			oPainter.drawRect(x, y, w, h)
			cFile = aDefs[aItem[C_I_EL]][:file]
			if cFile = "" { cFile = "(no file)" }
			chartText(oPainter, aDefs[aItem[C_I_EL]][:font], "Sub-report : " + cFile, x + 30, y + 30, "left", "#546e7a")
		else
			oPainter.translate(x, y)
			for aSub in aItem[C_I_DATA][1] { drawItem(oPainter, aSub) }
		}
		oPainter.restore()

	func setNoBrush oPainter
		oPainter.setBrush(new qBrush())		# NoBrush is the default style (0)

	func fillBox oPainter, x, y, w, h, cColor
		oPainter.fillRect(x, y, w, h, brush(cColor))

	func mixColor cColor1, cColor2, nT
		aA = rptColorToRGB(cColor1)
		aB = rptColorToRGB(cColor2)
		return rptRGBToColor( floor(aA[1] + (aB[1] - aA[1]) * nT),
				      floor(aA[2] + (aB[2] - aA[2]) * nT),
				      floor(aA[3] + (aB[3] - aA[3]) * nT) )

	func fillGradient oPainter, x, y, w, h, cColor1, cColor2, cDirection
		# Linear gradient drawn as thin strips (works for screen, printer and PDF)
		if cDirection = "horizontal" { nExtent = w else nExtent = h }
		nSteps = rptMin(64, rptMax(2, floor(nExtent / 3)))
		for i = 0 to nSteps - 1 {
			nP0 = floor(i * nExtent / nSteps)
			nP1 = floor((i + 1) * nExtent / nSteps)
			if i < nSteps - 1 { nP1 += 3 }		# overlap : no seams
			oBrush = brush(mixColor(cColor1, cColor2, i / (nSteps - 1)))
			if cDirection = "horizontal" {
				oPainter.fillRect(x + nP0, y, nP1 - nP0, h, oBrush)
			else
				oPainter.fillRect(x, y + nP0, w, nP1 - nP0, oBrush)
			}
		}

	func fillElem oPainter, x, y, w, h, aDef
		# Background of an element : solid color or gradient (fill -> fill2)
		if aDef[:fill] = "" { return }
		if aDef[:fill2] != "" {
			fillGradient(oPainter, x, y, w, h, aDef[:fill], aDef[:fill2], aDef[:gradient])
		else
			fillBox(oPainter, x, y, w, h, aDef[:fill])
		}

	func shapePath cShape, x, y, w, h, nRadius
		oPath = new qPainterPath()
		switch cShape {
			case "ellipse"
				oPath.addEllipse(x, y, w, h)
			case "rounded"
				oPath.addRoundedRect(x, y, w, h, nRadius, nRadius, 0)
			case "pill"
				nR = rptMin(w, h) / 2
				oPath.addRoundedRect(x, y, w, h, nR, nR, 0)
			case "triangle"
				oPath.moveTo(x + w / 2, y)
				oPath.lineTo(x + w, y + h)
				oPath.lineTo(x, y + h)
				oPath.closeSubpath()
			case "diamond"
				oPath.moveTo(x + w / 2, y)
				oPath.lineTo(x + w, y + h / 2)
				oPath.lineTo(x + w / 2, y + h)
				oPath.lineTo(x, y + h / 2)
				oPath.closeSubpath()
			case "arrow"
				oPath.moveTo(x, y + h / 4)
				oPath.lineTo(x + w * 0.6, y + h / 4)
				oPath.lineTo(x + w * 0.6, y)
				oPath.lineTo(x + w, y + h / 2)
				oPath.lineTo(x + w * 0.6, y + h)
				oPath.lineTo(x + w * 0.6, y + h * 0.75)
				oPath.lineTo(x, y + h * 0.75)
				oPath.closeSubpath()
			else
				oPath.addRect(x, y, w, h)
		}
		return oPath

	func drawBorders oPainter, x, y, w, h, cBorder, cColor, nWidth
		# cBorder contains any of L T R B
		if cBorder = "" { return }
		oPainter.setPen(pen(cColor, nWidth, 1))
		nHalf = floor(nWidth / 2)
		if substr(cBorder, "L") > 0 { oPainter.drawLine(x + nHalf, y, x + nHalf, y + h) }
		if substr(cBorder, "R") > 0 { oPainter.drawLine(x + w - nHalf, y, x + w - nHalf, y + h) }
		if substr(cBorder, "T") > 0 { oPainter.drawLine(x, y + nHalf, x + w, y + nHalf) }
		if substr(cBorder, "B") > 0 { oPainter.drawLine(x, y + h - nHalf, x + w, y + h - nHalf) }

	func drawText oPainter, aItem
		nEl = aItem[C_I_EL]
		x = aItem[C_I_X]
		y = aItem[C_I_Y]
		w = aItem[C_I_W]
		h = aItem[C_I_H]
		nRot = aDefs[nEl][:rotdeg]
		lFade = ( aDefs[nEl][:opacity] < 100 )
		if lFade {
			oPainter.save()
			oPainter.setOpacity(aDefs[nEl][:opacity] / 100)
		}
		if nRot != 0 {
			# Draw in a rotated frame centred on the element
			oPainter.save()
			oPainter.translate(x + floor(w / 2), y + floor(h / 2))
			oPainter.rotate(nRot)
			if aDefs[nEl][:rotswap] {
				nTmp = w
				w = h
				h = nTmp
			}
			x = 0 - floor(w / 2)
			y = 0 - floor(h / 2)
		}
		fillElem(oPainter, x, y, w, h, aDefs[nEl])
		aLines = aItem[C_I_DATA]
		nFont = aDefs[nEl][:font]
		if aDefs[nEl][:rich] {
			drawRichBody(oPainter, aItem, x, y, w, h)
		elseif len(aLines) > 0 and not ( len(aLines) = 1 and aLines[1] = "" )
			nPad = aDefs[nEl][:padu]
			nLeft = x + nPad
			nRight = x + w - nPad
			nTop = y + nPad
			nBottom = y + h - nPad
			cBorder = aDefs[nEl][:border]
			nBW = aDefs[nEl][:bwu]
			if substr(cBorder, "L") > 0 { nLeft += nBW }
			if substr(cBorder, "R") > 0 { nRight -= nBW }
			if substr(cBorder, "T") > 0 { nTop += nBW }
			if substr(cBorder, "B") > 0 { nBottom -= nBW }
			nLineH = oFonts.lineHeight(nFont)
			nTextH = len(aLines) * nLineH
			switch aDefs[nEl][:valign] {
				case "middle"	nTextY = nTop + floor( (nBottom - nTop - nTextH) / 2 )
				case "bottom"	nTextY = nBottom - nTextH
				else		nTextY = nTop
			}
			oPainter.save()
			oPainter.setClipRect(x, y, w, h, 1)
			oPainter.setFont(oFonts.qfont(nFont))
			oPainter.setPen(pen(aDefs[nEl][:color], 1, 1))
			if aDefs[nEl][:rtl] { oPainter.setLayoutDirection(1) }
			nAscent = oFonts.ascent(nFont)
			cAlign = aDefs[nEl][:align]
			lRtlText = aDefs[nEl][:rtl]
			nLenLines = len(aLines)
			for i = 1 to nLenLines {
				cLine = aLines[i]
				if cLine != "" {
					if lRtlText { nWidth = oFonts.bidiWidth(nFont, cLine) else nWidth = oFonts.textWidth(nFont, cLine) }
					switch cAlign {
						case "center"	nTextX = nLeft + floor( (nRight - nLeft - nWidth) / 2 )
						case "right"	nTextX = nRight - nWidth
						else		nTextX = nLeft
					}
					if lRtlText {
						oFonts.drawBidi(oPainter, nFont, nTextX, nTextY + (i - 1) * nLineH + nAscent, cLine, 1)
					else
						oPainter.drawText(nTextX, nTextY + (i - 1) * nLineH + nAscent, cLine)
					}
				}
			}
			oPainter.restore()
		}
		drawBorders(oPainter, x, y, w, h, aDefs[nEl][:border], aDefs[nEl][:bordercolor], aDefs[nEl][:bwu])
		if nRot != 0 { oPainter.restore() }
		if lFade { oPainter.restore() }

	func drawRichBody oPainter, aItem, x, y, w, h
		# Rich text : every line holds segments with their own font and color
		nEl = aItem[C_I_EL]
		aDef = aDefs[nEl]
		aLines = aItem[C_I_DATA]
		if len(aLines) = 0 { return }
		nPad = aDef[:padu]
		nLeft = x + nPad
		nRight = x + w - nPad
		nTop = y + nPad
		nBottom = y + h - nPad
		cBorder = aDef[:border]
		nBW = aDef[:bwu]
		if substr(cBorder, "L") > 0 { nLeft += nBW }
		if substr(cBorder, "R") > 0 { nRight -= nBW }
		if substr(cBorder, "T") > 0 { nTop += nBW }
		if substr(cBorder, "B") > 0 { nBottom -= nBW }
		nTextH = 0
		for aLine in aLines { nTextH += aLine[3] }
		switch aDef[:valign] {
			case "middle"	nTextY = nTop + floor( (nBottom - nTop - nTextH) / 2 )
			case "bottom"	nTextY = nBottom - nTextH
			else		nTextY = nTop
		}
		oPainter.save()
		oPainter.setClipRect(x, y, w, h, 1)
		if aDef[:rtl] { oPainter.setLayoutDirection(1) }
		for aLine in aLines {
			switch aDef[:align] {
				case "center"	nTextX = nLeft + floor( (nRight - nLeft - aLine[2]) / 2 )
				case "right"	nTextX = nRight - aLine[2]
				else		nTextX = nLeft
			}
			nBase = nTextY + aLine[4]
			if aDef[:rtl] {
				# right to left : the segments follow each other from the right end of the line
				nTextX += aLine[2]
				for aSeg in aLine[1] {
					nTextX -= oFonts.bidiWidth(aSeg[2], aSeg[1])
					oPainter.setFont(oFonts.qfont(aSeg[2]))
					oPainter.setPen(pen(aSeg[3], 1, 1))
					oFonts.drawBidi(oPainter, aSeg[2], nTextX, nBase, aSeg[1], 1)
				}
			else
				for aSeg in aLine[1] {
					oPainter.setFont(oFonts.qfont(aSeg[2]))
					oPainter.setPen(pen(aSeg[3], 1, 1))
					oPainter.drawText(nTextX, nBase, aSeg[1])
					nTextX += oFonts.textWidth(aSeg[2], aSeg[1])
				}
			}
			nTextY += aLine[3]
		}
		oPainter.restore()

	func drawLine oPainter, aItem
		nEl = aItem[C_I_EL]
		x = aItem[C_I_X]
		y = aItem[C_I_Y]
		w = aItem[C_I_W]
		h = aItem[C_I_H]
		oPainter.setPen(pen(aDefs[nEl][:linecolor], aDefs[nEl][:lwu], penStyle(aDefs[nEl][:pen])))
		switch aDefs[nEl][:style] {
			case "vertical"		oPainter.drawLine(x, y, x, y + h)
			case "diagonal"		oPainter.drawLine(x, y, x + w, y + h)
			case "diagonal2"	oPainter.drawLine(x, y + h, x + w, y)
			else			oPainter.drawLine(x, y, x + w, y)
		}

	func drawShape oPainter, aItem
		nEl = aItem[C_I_EL]
		x = aItem[C_I_X]
		y = aItem[C_I_Y]
		w = aItem[C_I_W]
		h = aItem[C_I_H]
		aDef = aDefs[nEl]
		nBW = aDef[:bwu]
		if aDef[:bordercolor] = "" { nBW = 0 }
		nShadow = aDef[:shadowu]
		# Keep the pen inside the element rectangle
		nHalf = floor(nBW / 2)
		nRoom = nShadow
		xi = x + nHalf
		yi = y + nHalf
		wi = w - nBW - nRoom
		hi = h - nBW - nRoom
		if wi < 1 or hi < 1 { return }
		oPath = shapePath(aDef[:shape], xi, yi, wi, hi, aDef[:ru])
		oPainter.save()
		if nShadow > 0 {
			oPainter.setOpacity(0.18)
			oShadow = shapePath(aDef[:shape], xi + nShadow, yi + nShadow, wi, hi, aDef[:ru])
			oPainter.fillPath(oShadow, brush("#000000"))
		}
		oPainter.setOpacity(aDef[:opacity] / 100)
		if aDef[:fill] != "" {
			oPainter.save()
			oPainter.setClipPath(oPath, 1)
			xv = aItem[C_I_DATA]
			if isnumber(xv) {
				# data bar : track + filled part
				fillBox(oPainter, xi, yi, wi, hi, aDef[:trackcolor])
				nPct = rptClamp(xv, 0, 100)
				oPainter.setClipRect(xi, yi, floor(wi * nPct / 100), hi, 2)
			}
			fillElem(oPainter, xi, yi, wi, hi, aDef)
			oPainter.restore()
		}
		if nBW > 0 {
			oPainter.setPen(pen(aDef[:bordercolor], nBW, penStyle(aDef[:pen])))
			setNoBrush(oPainter)
			oPainter.drawPath(oPath)
		}
		oPainter.restore()

	func loadPixmap cPath, w, h, cFit
		# Returns the pixmap scaled for the item (cached) or NULL when it can't be loaded
		cKey = cPath + "|" + w + "|" + h + "|" + cFit
		nPos = find(aPixKeys, cKey)
		if nPos > 0 { return aPixmaps[nPos] }
		if cPath = "" or not fexists(cPath) { return ""  }
		oPix = new qPixmap(cPath)
		if oPix.isNull() { return "" }
		switch cFit {
			case "stretch"	oScaled = oPix.scaled(w, h, 0, 1)
			case "center"	oScaled = oPix
			case "cover"	oScaled = oPix.scaled(w, h, 2, 1)
			else		oScaled = oPix.scaled(w, h, 1, 1)
		}
		aPixKeys + cKey
		aPixmaps + oScaled
		return oScaled

	func drawImage oPainter, aItem
		nEl = aItem[C_I_EL]
		x = aItem[C_I_X]
		y = aItem[C_I_Y]
		w = aItem[C_I_W]
		h = aItem[C_I_H]
		aDef = aDefs[nEl]
		oPix = loadPixmap(aItem[C_I_DATA], w, h, aDef[:fit])
		oPainter.save()
		oPainter.setOpacity(aDef[:opacity] / 100)
		cClip = aDef[:clip]
		if cClip != "" {
			oPath = shapePath(cClip, x, y, w, h, aDef[:ru])
			oPainter.setClipPath(oPath, 1)
		else
			oPainter.setClipRect(x, y, w, h, 1)
		}
		fillElem(oPainter, x, y, w, h, aDef)
		if isstring(oPix) {
			# Placeholder
			oPainter.setPen(pen("#999999", 2, 3))
			setNoBrush(oPainter)
			oPainter.drawRect(x, y, w, h)
			oPainter.drawLine(x, y, x + w, y + h)
			oPainter.drawLine(x, y + h, x + w, y)
		else
			nPW = oPix.width()
			nPH = oPix.height()
			oPainter.drawPixmap(x + floor((w - nPW) / 2), y + floor((h - nPH) / 2), oPix)
		}
		oPainter.restore()
		if cClip != "" {
			if aDef[:border] != "" {
				oPainter.save()
				oPainter.setPen(pen(aDef[:bordercolor], aDef[:bwu], 1))
				setNoBrush(oPainter)
				oPainter.drawPath(oPath)
				oPainter.restore()
			}
		else
			drawBorders(oPainter, x, y, w, h, aDef[:border], aDef[:bordercolor], aDef[:bwu])
		}

	func qrMatrix cData, cLevel
		# QR modules (cached) : [ size, rows ]
		cKey = cLevel + "|" + cData
		nPos = find(aQRKeys, cKey)
		if nPos > 0 { return aQRMatrices[nPos] }
		aMatrix = rptQRMatrix(cData, cLevel)
		aQRKeys + cKey
		aQRMatrices + aMatrix
		return aMatrix

	func drawQR oPainter, aItem
		nEl = aItem[C_I_EL]
		x = aItem[C_I_X]
		y = aItem[C_I_Y]
		w = aItem[C_I_W]
		h = aItem[C_I_H]
		aDef = aDefs[nEl]
		cData = aItem[C_I_DATA]
		nFont = aDef[:font]
		nTextH = 0
		if aDef[:showtext] { nTextH = oFonts.lineHeight(nFont) }
		aMatrix = qrMatrix(cData, aDef[:qrlevel])
		nModules = aMatrix[1]
		nQuiet = rptClamp(floor(rptNum(aDef[:quiet])), 0, 8)
		nTotal = nModules + 2 * nQuiet
		nAvail = rptMin(w, h - nTextH)
		nCell = floor(nAvail / rptMax(nTotal, 1))
		if nModules = 0 or nCell < 1 {
			# Not encodable : placeholder
			oPainter.setPen(pen("#c0392b", 2, 3))
			setNoBrush(oPainter)
			oPainter.drawRect(x, y, w, h - nTextH)
			chartText(oPainter, nFont, "QR", x + floor(w / 2), y + floor((h - nTextH) / 2) - 40, "center", "#c0392b")
			return
		}
		nSize = nCell * nTotal
		x0 = x + floor((w - nSize) / 2)
		if aDef[:fill] != "" { fillBox(oPainter, x0, y, nSize, nSize, aDef[:fill]) }
		oBrush = brush(aDef[:color])
		for r = 1 to nModules {
			cRow = aMatrix[2][r]
			nStart = 0
			for c = 1 to nModules + 1 {
				if c <= nModules and cRow[c] = "1" {
					if nStart = 0 { nStart = c }
				else
					if nStart > 0 {
						oPainter.fillRect(x0 + (nQuiet + nStart - 1) * nCell, y + (nQuiet + r - 1) * nCell,
								  (c - nStart) * nCell, nCell, oBrush)
						nStart = 0
					}
				}
			}
		}
		if nTextH > 0 {
			chartText(oPainter, nFont, chartFit(nFont, cData, w), x + floor(w / 2), y + nSize, "center", aDef[:color])
		}

	func drawBarcode oPainter, aItem
		nEl = aItem[C_I_EL]
		x = aItem[C_I_X]
		y = aItem[C_I_Y]
		w = aItem[C_I_W]
		h = aItem[C_I_H]
		if lower(aDefs[nEl][:kind]) = "qr" {
			drawQR(oPainter, aItem)
			return
		}
		if aDefs[nEl][:fill] != "" { fillBox(oPainter, x, y, w, h, aDefs[nEl][:fill]) }
		aCode = rptBarcode(aDefs[nEl][:kind], aItem[C_I_DATA])
		aBars = aCode[1]
		nModules = aCode[2]
		cText = aCode[3]
		nTextH = 0
		if aDefs[nEl][:showtext] {
			nTextH = oFonts.lineHeight(aDefs[nEl][:font])
		}
		nBarH = h - nTextH
		if nModules > 0 and nBarH > 0 {
			cColor = aDefs[nEl][:color]
			for aBar in aBars {
				nX1 = x + floor( aBar[1] * w / nModules )
				nX2 = x + floor( (aBar[1] + aBar[2]) * w / nModules )
				oPainter.fillRect(nX1, y, rptMax(nX2 - nX1, 1), nBarH, brush(cColor))
			}
		}
		if nTextH > 0 and cText != "" {
			nFont = aDefs[nEl][:font]
			oPainter.setFont(oFonts.qfont(nFont))
			oPainter.setPen(pen(aDefs[nEl][:color], 1, 1))
			nWidth = oFonts.textWidth(nFont, cText)
			oPainter.drawText(x + floor((w - nWidth) / 2), y + nBarH + oFonts.ascent(nFont), cText)
		}
