/*
**	Project : Ring Report Designer
**	File    : libraries/reportlib/chartpainter.ring
**	Purpose : Draws chart items (bar, hbar, line, area, pie, donut)
**
**	ReportRenderer inherits from this class and provides : oFonts aDefs pen() brush()
**	fillElem() fillGradient() setNoBrush()
*/

class ReportChartPainter

	# Text with its top-left corner at (x,y) - cAlign tells what x means
	func chartText oPainter, nFont, cText, x, y, cAlign, cColor
		lRtlText = oFonts.hasRtlText(cText)
		if lRtlText { nWidth = oFonts.bidiWidth(nFont, cText) else nWidth = oFonts.textWidth(nFont, cText) }
		if cAlign = "center" {
			x -= floor(nWidth / 2)
		but cAlign = "right"
			x -= nWidth
		}
		oPainter.setFont(oFonts.qfont(nFont))
		oPainter.setPen(pen(cColor, 1, 1))
		if lRtlText {
			oFonts.drawBidi(oPainter, nFont, x, y + oFonts.ascent(nFont), cText, oPainter.layoutDirection())
		else
			oPainter.drawText(x, y + oFonts.ascent(nFont), cText)
		}

	# Shorten a text to fit a width
	func chartFit nFont, cText, nMaxWidth
		if oFonts.textWidth(nFont, cText) <= nMaxWidth { return cText }
		nTextLen = len(cText)
		while nTextLen > 1 {
			nTextLen--
			cText = left(cText, nTextLen)
			if oFonts.textWidth(nFont, cText + "..") <= nMaxWidth { return cText + ".." }
		}
		return cText

	func chartFmt aDef, nValue
		if aDef[:format] != "" { return rptFormat(nValue, aDef[:format]) }
		if nValue = floor(nValue) { return rptFormat(nValue, "#,##0") }
		return rptStr(rptRound(nValue, 2))

	func chartColor aDef, i
		aList = aDef[:colorlist]
		return aList[ (i - 1) % len(aList) + 1 ]

	func drawChart oPainter, aItem
		nEl = aItem[C_I_EL]
		x = aItem[C_I_X]
		y = aItem[C_I_Y]
		w = aItem[C_I_W]
		h = aItem[C_I_H]
		aDef = aDefs[nEl]
		aLabels = aItem[C_I_DATA][1]
		aNames = aItem[C_I_DATA][2]
		aValues = aItem[C_I_DATA][3]
		nFont = aDef[:font]
		nPad = 25
		oPainter.save()
		oPainter.setClipRect(x, y, w, h, 1)
		fillElem(oPainter, x, y, w, h, aDef)
		nLeft = x + nPad
		nRight = x + w - nPad
		nTop = y + nPad
		nBottom = y + h - nPad
		if aDef[:title] != "" {
			chartText(oPainter, aDef[:fontt], aDef[:title], nLeft, nTop, "left", aDef[:titlecolor])
			nTop += oFonts.lineHeight(aDef[:fontt]) + nPad
		}
		lPie = ( aDef[:kind] = "pie" or aDef[:kind] = "donut" )
		nSeries = len(aValues)
		if len(aLabels) = 0 or nSeries = 0 {
			chartText(oPainter, nFont, "No data", x + floor(w / 2), y + floor(h / 2) - 40, "center", "#9aa8b5")
		else
			# Legend
			if lPie { aLegend = aLabels else aLegend = aNames }
			cLegend = lower(aDef[:legend])
			if cLegend = "auto" {
				if lPie { cLegend = "right" else cLegend = "bottom" }
				if not lPie and nSeries < 2 { cLegend = "none" }
			}
			if cLegend = "bottom" {
				nHeight = chartLegend(oPainter, aDef, aLegend, nLeft, nRight, nBottom, "bottom", false)
				chartLegend(oPainter, aDef, aLegend, nLeft, nRight, nBottom, "bottom", true)
				nBottom -= nHeight + nPad
			elseif cLegend = "right"
				nWidth = chartLegend(oPainter, aDef, aLegend, nLeft, nRight, nTop, "right", false)
				chartLegend(oPainter, aDef, aLegend, nLeft, nRight, nTop, "right", true)
				nRight -= nWidth + nPad
			}
			if nRight - nLeft > 50 and nBottom - nTop > 50 {
				switch aDef[:kind] {
					case "pie"	chartPie(oPainter, aDef, aLabels, aValues, nLeft, nTop, nRight, nBottom, false)
					case "donut"	chartPie(oPainter, aDef, aLabels, aValues, nLeft, nTop, nRight, nBottom, true)
					case "hbar"	chartHBars(oPainter, aDef, aLabels, aValues, nLeft, nTop, nRight, nBottom)
					else		chartCartesian(oPainter, aDef, aLabels, aValues, nLeft, nTop, nRight, nBottom)
				}
			}
		}
		oPainter.restore()
		if aDef[:bordercolor] != "" {
			oPainter.setPen(pen(aDef[:bordercolor], aDef[:bwu], 1))
			setNoBrush(oPainter)
			nHalf = floor(aDef[:bwu] / 2)
			oPainter.drawRect(x + nHalf, y + nHalf, w - aDef[:bwu], h - aDef[:bwu])
		}

	# Legend : returns the height (bottom) or the width (right) it needs
	func chartLegend oPainter, aDef, aItems, nLeft, nRight, nEdge, cPosition, lDraw
		nFont = aDef[:font]
		nBox = floor(oFonts.lineHeight(nFont) * 0.7)
		nRowH = oFonts.lineHeight(nFont) + 8
		if cPosition = "right" {
			nMaxW = 0
			for cItem in aItems { nMaxW = rptMax(nMaxW, oFonts.textWidth(nFont, cItem)) }
			nMaxW = rptMin(nMaxW, floor((nRight - nLeft) * 0.4))
			nTotalW = nBox + 12 + nMaxW
			if lDraw {
				nLenItems = len(aItems)
				for i = 1 to nLenItems {
					yy = nEdge + (i - 1) * nRowH
					oPainter.fillRect(nRight - nTotalW, yy + 2, nBox, nBox, brush(chartColor(aDef, i)))
					chartText(oPainter, nFont, chartFit(nFont, aItems[i], nMaxW), nRight - nTotalW + nBox + 12, yy, "left", aDef[:textcolor])
				}
			}
			return nTotalW
		}
		# bottom : flowing rows
		nRows = 1
		xx = nLeft
		aRowStart = []
		nLenItems = len(aItems)
		for i = 1 to nLenItems {
			nItemW = nBox + 12 + oFonts.textWidth(nFont, aItems[i]) + 30
			if xx + nItemW > nRight and xx > nLeft {
				nRows++
				xx = nLeft
			}
			aRowStart + [ xx, nRows ]
			xx += nItemW
		}
		nTotalH = nRows * nRowH
		if lDraw {
			nLenItems = len(aItems)
			for i = 1 to nLenItems {
				xx = aRowStart[i][1]
				yy = nEdge - nTotalH + (aRowStart[i][2] - 1) * nRowH
				oPainter.fillRect(xx, yy + 2, nBox, nBox, brush(chartColor(aDef, i)))
				chartText(oPainter, nFont, aItems[i], xx + nBox + 12, yy, "left", aDef[:textcolor])
			}
		}
		return nTotalH

	# Values range of the series (stacked bars add the values of one category)
	func chartRange aDef, aValues, nCats
		nMin = 0
		nMax = 0
		lStack = ( aDef[:stacked] and aDef[:kind] = "bar" )
		for i = 1 to nCats {
			nPos = 0
			nNeg = 0
			nLenValues = len(aValues)
			for s = 1 to nLenValues {
				v = aValues[s][i]
				if lStack {
					if v >= 0 { nPos += v else nNeg += v }
				else
					nMax = rptMax(nMax, v)
					nMin = rptMin(nMin, v)
				}
			}
			nMax = rptMax(nMax, nPos)
			nMin = rptMin(nMin, nNeg)
		}
		if aDef[:kind] = "line" {
			# a line chart does not need the zero line
			nLo = aValues[1][1]
			nLenValues = len(aValues)
			for s = 1 to nLenValues {
				for i = 1 to nCats { nLo = rptMin(nLo, aValues[s][i]) }
			}
			if nLo > 0 { nMin = nLo - (nMax - nLo) * 0.1 }
		}
		return [ nMin, nMax ]

	# bar, line, area
	func chartCartesian oPainter, aDef, aLabels, aValues, nLeft, nTop, nRight, nBottom
		nFont = aDef[:font]
		nCats = len(aLabels)
		nSeries = len(aValues)
		nLineH = oFonts.lineHeight(nFont)
		aRange = chartRange(aDef, aValues, nCats)
		aTicks = rptNiceTicks(aRange[1], aRange[2], 5)
		nAxisMin = aTicks[1]
		nAxisMax = aTicks[1] + aTicks[2] * aTicks[3]
		nAxisW = 0
		for t = 0 to aTicks[3] {
			nAxisW = rptMax(nAxisW, oFonts.textWidth(nFont, chartFmt(aDef, nAxisMin + t * aTicks[2])))
		}
		ax1 = nLeft + nAxisW + 20
		ax2 = nRight
		ay1 = nTop + nLineH
		ay2 = nBottom - nLineH - 15
		if ax2 - ax1 < 20 or ay2 - ay1 < 20 { return }
		nSlot = (ax2 - ax1) / nCats
		nScaleY = (ay2 - ay1) / (nAxisMax - nAxisMin)
		# Grid and value axis
		for t = 0 to aTicks[3] {
			nValue = nAxisMin + t * aTicks[2]
			yy = floor(ay2 - (nValue - nAxisMin) * nScaleY)
			if aDef[:grid] or t = 0 {
				oPainter.setPen(pen("#e3e8ee", 2, 1))
				oPainter.drawLine(ax1, yy, ax2, yy)
			}
			chartText(oPainter, nFont, chartFmt(aDef, nValue), ax1 - 12, yy - floor(nLineH / 2), "right", aDef[:textcolor])
		}
		nZeroY = floor(ay2 - (0 - nAxisMin) * nScaleY)
		if nZeroY >= ay1 and nZeroY <= ay2 {
			oPainter.setPen(pen("#9aa8b5", 3, 1))
			oPainter.drawLine(ax1, nZeroY, ax2, nZeroY)
		}
		# Category labels (every k-th label when they do not fit)
		nWidest = 0
		for cLabel in aLabels { nWidest = rptMax(nWidest, oFonts.textWidth(nFont, cLabel)) }
		nEvery = ceil( (nWidest + 12) / nSlot )
		for i = 1 to nCats {
			if (i - 1) % nEvery = 0 {
				chartText(oPainter, nFont, aLabels[i], ax1 + floor(nSlot * (i - 0.5)), ay2 + 12, "center", aDef[:textcolor])
			}
		}
		cKind = aDef[:kind]
		if cKind = "bar" {
			lStack = aDef[:stacked]
			nGroup = nSlot * 0.72
			if lStack { nBarW = nGroup else nBarW = nGroup / nSeries }
			aPos = []
			aNeg = []
			for i = 1 to nCats {
				aPos + 0
				aNeg + 0
			}
			for i = 1 to nCats {
				nX0 = ax1 + nSlot * (i - 1) + (nSlot - nGroup) / 2
				for s = 1 to nSeries {
					v = aValues[s][i]
					if lStack {
						if v >= 0 {
							nFrom = aPos[i]
							aPos[i] = aPos[i] + v
							nTo = aPos[i]
						else
							nFrom = aNeg[i]
							aNeg[i] = aNeg[i] + v
							nTo = aNeg[i]
						}
						bx = floor(nX0)
					else
						nFrom = 0
						nTo = v
						bx = floor(nX0 + (s - 1) * nBarW)
					}
					yTop = floor(ay2 - (rptMax(nFrom, nTo) - nAxisMin) * nScaleY)
					yBot = floor(ay2 - (rptMin(nFrom, nTo) - nAxisMin) * nScaleY)
					nBarH = rptMax(yBot - yTop, 1)
					cColor = chartColor(aDef, s)
					if lStack and nSeries = 1 { cColor = chartColor(aDef, i) }
					fillGradient(oPainter, bx, yTop, floor(nBarW) - 2, nBarH, rptMixColor(cColor, "#ffffff", 0.3), cColor, "vertical")
					if aDef[:showvalues] and not lStack and ( nCats * nSeries <= 16 ) {
						if v >= 0 { yText = yTop - nLineH - 4 else yText = yBot + 4 }
						chartText(oPainter, nFont, chartFmt(aDef, v), bx + floor(nBarW / 2), yText, "center", aDef[:textcolor])
					}
				}
			}
		else
			# line and area
			for s = 1 to nSeries {
				cColor = chartColor(aDef, s)
				oPath = new qPainterPath()
				aX = []
				aY = []
				for i = 1 to nCats {
					aX + floor(ax1 + nSlot * (i - 0.5))
					aY + floor(ay2 - (aValues[s][i] - nAxisMin) * nScaleY)
				}
				oPath.moveTo(aX[1], aY[1])
				for i = 2 to nCats { oPath.lineTo(aX[i], aY[i]) }
				if cKind = "area" {
					nBase = rptMin(rptMax(nZeroY, ay1), ay2)
					oArea = new qPainterPath()
					oArea.moveTo(aX[1], nBase)
					for i = 1 to nCats { oArea.lineTo(aX[i], aY[i]) }
					oArea.lineTo(aX[nCats], nBase)
					oArea.closeSubpath()
					oPainter.save()
					oPainter.setOpacity(0.28)
					oPainter.fillPath(oArea, brush(cColor))
					oPainter.restore()
				}
				oPainter.setPen(pen(cColor, 9, 1))
				setNoBrush(oPainter)
				oPainter.drawPath(oPath)
				oPainter.setBrush(brush("#ffffff"))
				oPainter.setPen(pen(cColor, 7, 1))
				for i = 1 to nCats { oPainter.drawEllipse(aX[i] - 14, aY[i] - 14, 28, 28) }
				setNoBrush(oPainter)
				if aDef[:showvalues] and nCats * nSeries <= 16 {
					for i = 1 to nCats {
						chartText(oPainter, nFont, chartFmt(aDef, aValues[s][i]), aX[i], aY[i] - nLineH - 18, "center", aDef[:textcolor])
					}
				}
			}
		}

	# Horizontal bars
	func chartHBars oPainter, aDef, aLabels, aValues, nLeft, nTop, nRight, nBottom
		nFont = aDef[:font]
		nCats = len(aLabels)
		nSeries = len(aValues)
		nLineH = oFonts.lineHeight(nFont)
		nLabelW = 0
		for cLabel in aLabels { nLabelW = rptMax(nLabelW, oFonts.textWidth(nFont, cLabel)) }
		nLabelW = rptMin(nLabelW, floor((nRight - nLeft) * 0.35))
		aRange = chartRange(aDef, aValues, nCats)
		aTicks = rptNiceTicks(aRange[1], aRange[2], 5)
		nAxisMin = aTicks[1]
		nAxisMax = aTicks[1] + aTicks[2] * aTicks[3]
		ax1 = nLeft + nLabelW + 20
		nReserve = rptMax(oFonts.textWidth(nFont, chartFmt(aDef, aRange[2])) + 14, floor(oFonts.textWidth(nFont, chartFmt(aDef, nAxisMax)) / 2) + 6)
		ax2 = nRight - nReserve
		ay1 = nTop
		ay2 = nBottom - nLineH - 15
		if ax2 - ax1 < 20 or ay2 - ay1 < 20 { return }
		nSlot = (ay2 - ay1) / nCats
		nScaleX = (ax2 - ax1) / (nAxisMax - nAxisMin)
		for t = 0 to aTicks[3] {
			nValue = nAxisMin + t * aTicks[2]
			xx = floor(ax1 + (nValue - nAxisMin) * nScaleX)
			if aDef[:grid] or t = 0 {
				oPainter.setPen(pen("#e3e8ee", 2, 1))
				oPainter.drawLine(xx, ay1, xx, ay2)
			}
			chartText(oPainter, nFont, chartFmt(aDef, nValue), xx, ay2 + 12, "center", aDef[:textcolor])
		}
		nGroup = nSlot * 0.72
		nBarH = nGroup / nSeries
		for i = 1 to nCats {
			nY0 = ay1 + nSlot * (i - 1) + (nSlot - nGroup) / 2
			chartText(oPainter, nFont, chartFit(nFont, aLabels[i], nLabelW), ax1 - 12,
				  floor(ay1 + nSlot * (i - 0.5) - nLineH / 2), "right", aDef[:textcolor])
			for s = 1 to nSeries {
				v = aValues[s][i]
				xA = floor(ax1 + (rptMin(0, v) - nAxisMin) * nScaleX)
				xB = floor(ax1 + (rptMax(0, v) - nAxisMin) * nScaleX)
				cColor = chartColor(aDef, s)
				by = floor(nY0 + (s - 1) * nBarH)
				fillGradient(oPainter, xA, by, rptMax(xB - xA, 1), floor(nBarH) - 2,
					     cColor, rptMixColor(cColor, "#ffffff", 0.3), "horizontal")
				if aDef[:showvalues] and nCats * nSeries <= 24 {
					chartText(oPainter, nFont, chartFmt(aDef, v), xB + 10, by + floor((nBarH - nLineH) / 2), "left", aDef[:textcolor])
				}
			}
		}

	# Pie and donut
	func chartPie oPainter, aDef, aLabels, aValues, nLeft, nTop, nRight, nBottom, lDonut
		nFont = aDef[:font]
		nCats = len(aLabels)
		nTotal = 0
		for i = 1 to nCats { nTotal += rptMax(aValues[1][i], 0) }
		if nTotal <= 0 {
			chartText(oPainter, nFont, "No data", floor((nLeft + nRight) / 2), floor((nTop + nBottom) / 2), "center", "#9aa8b5")
			return
		}
		nRadius = floor(rptMin(nRight - nLeft, nBottom - nTop) / 2) - 10
		cx = floor((nLeft + nRight) / 2)
		cy = floor((nTop + nBottom) / 2)
		nStart = 90
		for i = 1 to nCats {
			v = rptMax(aValues[1][i], 0)
			if v <= 0 { loop }
			nSweep = -360 * v / nTotal
			oPath = new qPainterPath()
			oPath.moveTo(cx, cy)
			oPath.arcTo(cx - nRadius, cy - nRadius, nRadius * 2, nRadius * 2, nStart, nSweep)
			oPath.closeSubpath()
			oPainter.setBrush(brush(chartColor(aDef, i)))
			oPainter.setPen(pen("#ffffff", 14, 1))
			oPainter.drawPath(oPath)
			nStart += nSweep
		}
		setNoBrush(oPainter)
		cBack = aDef[:fill]
		if cBack = "" { cBack = "#ffffff" }
		nHole = floor(nRadius * 0.55)
		if lDonut {
			oPainter.setBrush(brush(cBack))
			oPainter.setPen(pen(cBack, 1, 1))
			oPainter.drawEllipse(cx - nHole, cy - nHole, nHole * 2, nHole * 2)
			setNoBrush(oPainter)
			chartText(oPainter, aDef[:fontt], chartFmt(aDef, nTotal), cx, cy - oFonts.lineHeight(aDef[:fontt]), "center", aDef[:titlecolor])
			chartText(oPainter, nFont, "Total", cx, cy + 4, "center", aDef[:textcolor])
		}
		# Percentages
		if aDef[:showvalues] {
			nStart = 90
			if lDonut { nLabelR = nRadius * 0.78 else nLabelR = nRadius * 0.66 }
			for i = 1 to nCats {
				v = rptMax(aValues[1][i], 0)
				if v <= 0 { loop }
				nSweep = -360 * v / nTotal
				if nSweep <= -18 {
					nMid = (nStart + nSweep / 2) * 3.14159265 / 180
					lx = floor(cx + nLabelR * cos(nMid))
					ly = floor(cy - nLabelR * sin(nMid))
					chartText(oPainter, aDef[:fontb], "" + floor(v * 100 / nTotal + 0.5) + "%",
						  lx, ly - floor(oFonts.lineHeight(aDef[:fontb]) / 2), "center", "#ffffff")
				}
				nStart += nSweep
			}
		}
