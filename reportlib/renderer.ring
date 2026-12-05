/*
**	Project : Ring Report Designer
**	File    : reportlib/renderer.ring
**	Purpose : Draw display items using QPainter
**
**	The same renderer draws the designer canvas, the preview, the printer and the
**	PDF/image output.  The caller prepares the painter (translation and scale) so
**	that one painter unit = 1/10 mm.
*/

class ReportRenderer

	oFonts     = NULL
	aDefs      = []		# element definitions (from the generator)
	cBaseDir   = ""

	aPenKeys   = []
	aPens      = []
	aBrushKeys = []
	aBrushes   = []
	aPixKeys   = []
	aPixmaps   = []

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
		switch aItem[C_I_TYPE] {
			case C_IT_TEXT	drawText(oPainter, aItem)
			case C_IT_LINE	drawLine(oPainter, aItem)
			case C_IT_SHAPE	drawShape(oPainter, aItem)
			case C_IT_IMAGE	drawImage(oPainter, aItem)
			case C_IT_BARCODE	drawBarcode(oPainter, aItem)
		}

	func setNoBrush oPainter
		oPainter.setBrush(new qBrush())		# NoBrush is the default style (0)

	func fillBox oPainter, x, y, w, h, cColor
		oPainter.fillRect(x, y, w, h, brush(cColor))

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
		if aDefs[nEl][:fill] != "" { fillBox(oPainter, x, y, w, h, aDefs[nEl][:fill]) }
		aLines = aItem[C_I_DATA]
		nFont = aDefs[nEl][:font]
		if len(aLines) > 0 and not ( len(aLines) = 1 and aLines[1] = "" ) {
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
			nAscent = oFonts.ascent(nFont)
			cAlign = aDefs[nEl][:align]
			for i = 1 to len(aLines) {
				cLine = aLines[i]
				if cLine != "" {
					nWidth = oFonts.textWidth(nFont, cLine)
					switch cAlign {
						case "center"	nTextX = nLeft + floor( (nRight - nLeft - nWidth) / 2 )
						case "right"	nTextX = nRight - nWidth
						else		nTextX = nLeft
					}
					oPainter.drawText(nTextX, nTextY + (i - 1) * nLineH + nAscent, cLine)
				}
			}
			oPainter.restore()
		}
		drawBorders(oPainter, x, y, w, h, aDefs[nEl][:border], aDefs[nEl][:bordercolor], aDefs[nEl][:bwu])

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
		nBW = aDefs[nEl][:bwu]
		if aDefs[nEl][:fill] != "" {
			oPainter.setBrush(brush(aDefs[nEl][:fill]))
		else
			setNoBrush(oPainter)
		}
		oPainter.setPen(pen(aDefs[nEl][:bordercolor], nBW, 1))
		# Keep the pen inside the element rectangle
		nHalf = floor(nBW / 2)
		x += nHalf
		y += nHalf
		w -= nBW
		h -= nBW
		switch aDefs[nEl][:shape] {
			case "ellipse"	oPainter.drawEllipse(x, y, w, h)
			case "rounded"	oPainter.drawRoundedRect(x, y, w, h, aDefs[nEl][:ru], aDefs[nEl][:ru], 0)
			else		oPainter.drawRect(x, y, w, h)
		}
		setNoBrush(oPainter)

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
		if aDefs[nEl][:fill] != "" { fillBox(oPainter, x, y, w, h, aDefs[nEl][:fill]) }
		oPix = loadPixmap(aItem[C_I_DATA], w, h, aDefs[nEl][:fit])
		if isstring(oPix) {
			# Placeholder
			oPainter.setPen(pen("#999999", 2, 3))
			setNoBrush(oPainter)
			oPainter.drawRect(x, y, w, h)
			oPainter.drawLine(x, y, x + w, y + h)
			oPainter.drawLine(x, y + h, x + w, y)
		else
			oPainter.save()
			oPainter.setClipRect(x, y, w, h, 1)
			nPW = oPix.width()
			nPH = oPix.height()
			oPainter.drawPixmap(x + floor((w - nPW) / 2), y + floor((h - nPH) / 2), oPix)
			oPainter.restore()
		}
		drawBorders(oPainter, x, y, w, h, aDefs[nEl][:border], aDefs[nEl][:bordercolor], aDefs[nEl][:bwu])

	func drawBarcode oPainter, aItem
		nEl = aItem[C_I_EL]
		x = aItem[C_I_X]
		y = aItem[C_I_Y]
		w = aItem[C_I_W]
		h = aItem[C_I_H]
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
