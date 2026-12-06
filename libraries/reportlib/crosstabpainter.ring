/*
**	Project : Ring Report Designer
**	File    : libraries/reportlib/crosstabpainter.ring
**	Purpose : Draws cross-tab items (pivot tables)
**
**	Inherited by ReportRenderer (provides oFonts aDefs pen() fillBox() mixColor())
*/

class ReportCrosstabPainter from ReportChartPainter

	lCtMirror = false	# right to left table
	nCtX = 0
	nCtW = 0

	func crosstabHeight aDef, nRows
		# Height of the whole table (header row + rows + total row)
		return aDef[:rowhu] * ( 1 + nRows + aDef[:coltotals] )

	func ctCell oPainter, x, y, w, h, cText, cAlign, nFont, cFill, cColor
		if lCtMirror {
			# right to left table : the cell goes to the opposite side of the table
			x = nCtX + nCtW - (x - nCtX) - w
			if cAlign = "left" { cAlign = "right" }
		}
		if cFill != "" { fillBox(oPainter, x, y, w, h, cFill) }
		if cText = "" { return }
		if lCtMirror { oPainter.setLayoutDirection(1) }
		nPad = 15
		cText = chartFit(nFont, cText, w - 2 * nPad)
		nTextY = y + floor((h - oFonts.lineHeight(nFont)) / 2)
		if cAlign = "right" {
			chartText(oPainter, nFont, cText, x + w - nPad, nTextY, "right", cColor)
		elseif cAlign = "center"
			chartText(oPainter, nFont, cText, x + floor(w / 2), nTextY, "center", cColor)
		else
			chartText(oPainter, nFont, cText, x + nPad, nTextY, "left", cColor)
		}

	func drawCrosstab oPainter, aItem
		nEl = aItem[C_I_EL]
		x = aItem[C_I_X]
		y = aItem[C_I_Y]
		w = aItem[C_I_W]
		h = aItem[C_I_H]
		aDef = aDefs[nEl]
		aCols = aItem[C_I_DATA][1]
		aRows = aItem[C_I_DATA][2]
		aMatrix = aItem[C_I_DATA][3]
		aRowTot = aItem[C_I_DATA][4]
		aColTot = aItem[C_I_DATA][5]
		nGrand = aItem[C_I_DATA][6]
		nCols = len(aCols)
		nRows = len(aRows)
		lRT = aDef[:rowtotals]
		lCT = aDef[:coltotals]
		nFont = aDef[:font]
		nFontB = aDef[:fontb]
		nLines = 1 + nRows + lCT
		nRowH = aDef[:rowhu]
		if not aDef[:grow] { nRowH = rptMin(nRowH, floor(h / nLines)) }
		nLabelW = rptMin(aDef[:labelwu], floor(w / 2))
		nDataCols = nCols + lRT
		if nDataCols < 1 { nDataCols = 1 }
		nCellW = floor((w - nLabelW) / nDataCols)
		lCtMirror = aDef[:rtl]
		nCtX = x
		nCtW = w
		oPainter.save()
		oPainter.setClipRect(x, y, w, h, 1)
		# Heat map range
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
		# Header row
		nY = y
		ctCell(oPainter, x, nY, nLabelW, nRowH, aDef[:cornertext], "left", nFontB, aDef[:headfill], aDef[:headcolor])
		for c = 1 to nCols {
			ctCell(oPainter, x + nLabelW + (c - 1) * nCellW, nY, nCellW, nRowH, aCols[c], "right", nFontB, aDef[:headfill], aDef[:headcolor])
		}
		if lRT {
			ctCell(oPainter, x + nLabelW + nCols * nCellW, nY, nCellW, nRowH, aDef[:totallabel], "right", nFontB, aDef[:headfill], aDef[:headcolor])
		}
		nY += nRowH
		# Rows
		for r = 1 to nRows {
			cZebra = ""
			if aDef[:zebra] and r % 2 = 0 { cZebra = aDef[:zebrafill] }
			ctCell(oPainter, x, nY, nLabelW, nRowH, aRows[r], "left", nFontB, aDef[:labelfill], aDef[:labelcolor])
			for c = 1 to nCols {
				v = aMatrix[r][c]
				cFill = cZebra
				if aDef[:heat] and isnumber(v) and nMax > nMin {
					cFill = mixColor("#ffffff", aDef[:heatcolor], 0.12 + 0.78 * (v - nMin) / (nMax - nMin))
				}
				if isnumber(v) { cText = chartFmt(aDef, v) else cText = aDef[:empty] }
				ctCell(oPainter, x + nLabelW + (c - 1) * nCellW, nY, nCellW, nRowH, cText, "right", nFont, cFill, aDef[:textcolor])
			}
			if lRT {
				ctCell(oPainter, x + nLabelW + nCols * nCellW, nY, nCellW, nRowH, chartFmt(aDef, aRowTot[r]), "right", nFontB, aDef[:totalfill], aDef[:labelcolor])
			}
			nY += nRowH
		}
		# Total row
		if lCT {
			ctCell(oPainter, x, nY, nLabelW, nRowH, aDef[:totallabel], "left", nFontB, aDef[:totalfill], aDef[:labelcolor])
			for c = 1 to nCols {
				ctCell(oPainter, x + nLabelW + (c - 1) * nCellW, nY, nCellW, nRowH, chartFmt(aDef, aColTot[c]), "right", nFontB, aDef[:totalfill], aDef[:labelcolor])
			}
			if lRT {
				ctCell(oPainter, x + nLabelW + nCols * nCellW, nY, nCellW, nRowH, chartFmt(aDef, nGrand), "right", nFontB, aDef[:totalfill], aDef[:labelcolor])
			}
			nY += nRowH
		}
		# Grid
		oPainter.setPen(pen(aDef[:gridcolor], 2, 1))
		nBottom = y + nLines * nRowH
		nTableW = nLabelW + nDataCols * nCellW
		xT = x
		if lCtMirror { xT = x + w - nTableW }
		for r = 0 to nLines {
			oPainter.drawLine(xT, y + r * nRowH, xT + nTableW, y + r * nRowH)
		}
		for c = 0 to nDataCols {
			if lCtMirror { nLineX = xT + nTableW - nLabelW - c * nCellW else nLineX = x + nLabelW + c * nCellW }
			oPainter.drawLine(nLineX, y, nLineX, nBottom)
		}
		if lCtMirror { oPainter.drawLine(xT + nTableW, y, xT + nTableW, nBottom) else oPainter.drawLine(x, y, x, nBottom) }
		if aDef[:bordercolor] != "" {
			oPainter.setPen(pen(aDef[:bordercolor], aDef[:bwu], 1))
			setNoBrush(oPainter)
			oPainter.drawRect(xT, y, nTableW, nBottom - y)
		}
		oPainter.restore()
		lCtMirror = false
