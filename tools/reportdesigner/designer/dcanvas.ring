/*
**	Project : Ring Report Designer
**	File    : designer/dcanvas.ring
**	Purpose : The design canvas - draws the bands/elements and handles the mouse
**
**	The canvas is a QLabel showing a pixmap (inside a QScrollArea).  The pixmap is
**	rendered using the same renderer used by the preview (WYSIWYG) and mouse events
**	are received using QAllEvents (event filter), like the Form Designer.
*/

class DesignerCanvas from DesignerState

	oScroll      = NULL		# QScrollArea
	oCanvas      = NULL		# QLabel
	oFilter      = NULL		# QAllEvents
	oBasePix     = NULL		# rendered design (without selection)
	oCursor      = NULL
	oDG          = NULL		# generator (design mode)
	oRend        = NULL		# renderer

	# Layout of the last rendering (pixels)
	nScale       = 3.78		# pixels per mm
	aBandTop     = []
	aBandPxH     = []
	nPageX       = 0		# left of the paper
	nContentX    = 0		# left of the content area (after the left margin)
	nCanvasW     = 0
	nCanvasH     = 0

	# Mouse state
	nMode        = 0
	nDownX       = 0
	nDownY       = 0
	nCurX        = 0
	nCurY        = 0
	aOrig        = []		# original geometry of the dragged elements [ id, band, x, y, w, h ]
	nHandle      = 0
	nRotAngle    = 0
	nDragBand    = 0
	nRuleEl      = 0
	lDragMoved   = false
	nOrigHeight  = 0
	cStatusText  = ""

	# Canvas creation
	#--------------------------------------------------------------------------

	func createCanvas
		oCursor = new qCursor()
		oFontsRef = ref(oFonts)
		oDG = new ReportGenerator(oFontsRef)
		oDG.lDesignMode = true
		oRend = new ReportRenderer(oFontsRef)
		oCanvas = new qLabel(NULL) {
			setMouseTracking(true)
			setFocusPolicy(C_QT_STRONGFOCUS)
			setAlignment(Qt_AlignLeft | Qt_AlignTop)
		}
		oScroll = new qScrollArea(NULL) {
			setWidget(this.oCanvas)
			setStyleSheet("QScrollArea { background-color: #6b7782; border: 0; }")
		}
		oFilter = new qAllEvents(oCanvas) {
			setMouseButtonPressEvent(this.Method(:canvasPress))
			setMouseButtonReleaseEvent(this.Method(:canvasRelease))
			setMouseMoveEvent(this.Method(:canvasMove))
			setMouseButtonDblClickEvent(this.Method(:canvasDoubleClick))
			setKeyPressEvent(this.Method(:canvasKey))
			setWheelEvent(this.Method(:canvasWheel))
		}
		oCanvas.installEventFilter(oFilter)

	func setCursorShape nShape
		oCursor.setShape(nShape)
		oCanvas.setCursor(oCursor)

	# Geometry helpers
	#--------------------------------------------------------------------------

	func pxPerMm
		return 96 / 25.4 * nZoom

	func computeLayout
		nScale = pxPerMm()
		nPageX = C_D_GUTTER
		nContentX = nPageX + floor(oTpl.page(:ml) * nScale)
		aBandTop = []
		aBandPxH = []
		nY = C_D_RULERH + 8
		for b = 1 to oTpl.bandCount() {
			nH = rptMax(floor(oTpl.bandHeight(b) * nScale + 0.5), 12)
			aBandTop + nY
			aBandPxH + nH
			nY += nH + C_D_BANDGAP
		}
		nCanvasW = nPageX + floor(oTpl.pageWidth() * nScale) + C_D_PAD
		nCanvasH = nY + 40

	func bandAtY y
		# Band index under the pixel y (0 = none)
		nLenBandTop = len(aBandTop)
		for b = 1 to nLenBandTop {
			if y >= aBandTop[b] and y <= aBandTop[b] + aBandPxH[b] + C_D_BANDGAP - 1 { return b }
		}
		return 0

	func nearestBand y
		# The band under y, or the nearest one
		nFound = bandAtY(y)
		if nFound > 0 { return nFound }
		if len(aBandTop) = 0 { return 0 }
		if y < aBandTop[1] { return 1 }
		return len(aBandTop)

	func elementRect nID
		# Rectangle of an element in pixels : [ x, y, w, h ] (band top based)
		aPos = oTpl.findElement(nID)
		if aPos[1] = 0 or aPos[1] > len(aBandTop) { return [ 0, 0, 0, 0 ] }
		nX = nContentX + floor(oTpl.elementProp(nID, "x") * nScale + 0.5)
		nYpx = aBandTop[aPos[1]] + floor(oTpl.elementProp(nID, "y") * nScale + 0.5)
		nW = floor(oTpl.elementProp(nID, "w") * nScale + 0.5)
		nH = floor(oTpl.elementProp(nID, "h") * nScale + 0.5)
		return [ nX, nYpx, nW, nH ]

	func hitRect aRect
		# A bigger rectangle used for hit testing thin elements (lines)
		nW = rptMax(aRect[3], 6)
		nH = rptMax(aRect[4], 6)
		nX = aRect[1] - floor((nW - aRect[3]) / 2)
		nY = aRect[2] - floor((nH - aRect[4]) / 2)
		return [ nX, nY, nW, nH ]

	func handlePoints aRect
		# The 8 handle centers of a rectangle
		x = aRect[1]
		y = aRect[2]
		w = aRect[3]
		h = aRect[4]
		return [
			[ x, y ], [ x + floor(w/2), y ], [ x + w, y ],
			[ x + w, y + floor(h/2) ],
			[ x + w, y + h ], [ x + floor(w/2), y + h ], [ x, y + h ],
			[ x, y + floor(h/2) ]
		]

	func rotateHandlePos nID, nAngle
		# [ handleX, handleY, centerX, centerY, stemX, stemY ] : the rotate handle sits above the
		# element (following its angle) at a fixed distance from the visual top edge
		aRect = elementRect(nID)
		nCX = aRect[1] + aRect[3] / 2
		nCY = aRect[2] + aRect[4] / 2
		nHalf = aRect[4] / 2
		if nAngle = 90 or nAngle = 270 { nHalf = aRect[3] / 2 }
		nA = nAngle * 3.14159265358979 / 180
		nS = sin(nA)
		nC = cos(nA)
		nR = nHalf + 22
		return [ floor(nCX + nR * nS), floor(nCY - nR * nC), floor(nCX), floor(nCY),
			 floor(nCX + nHalf * nS), floor(nCY - nHalf * nC) ]

	func rotatedCorners nID, nAngle
		# The 4 corners of the element after rotating it around its center
		aRect = elementRect(nID)
		nCX = aRect[1] + aRect[3] / 2
		nCY = aRect[2] + aRect[4] / 2
		nA = nAngle * 3.14159265358979 / 180
		nS = sin(nA)
		nC = cos(nA)
		aOut = []
		for aOff in [ [-1,-1], [1,-1], [1,1], [-1,1] ] {
			nDX = aOff[1] * aRect[3] / 2
			nDY = aOff[2] * aRect[4] / 2
			aOut + [ floor(nCX + nDX * nC - nDY * nS), floor(nCY + nDX * nS + nDY * nC) ]
		}
		return aOut

	func elementAngle nID
		nAngle = oTpl.elementProp(nID, "rotate")
		if not isnumber(nAngle) { return 0 }
		return nAngle

	func angleFromMouse nID
		# Angle (degrees, 0 = up, clockwise) from the element center to the mouse
		aRect = elementRect(nID)
		nDX = nCurX - (aRect[1] + aRect[3] / 2)
		nDY = nCurY - (aRect[2] + aRect[4] / 2)
		nDeg = floor(atan2(nDX, -nDY) * 180 / 3.14159265358979 + 0.5)
		if isShiftDown() {
			nDeg = floor(nDeg / 15 + 0.5) * 15
		else
			for nSnap in [ -180, -90, 0, 90, 180 ] {
				if fabs(nDeg - nSnap) <= 3 { nDeg = nSnap }
			}
		}
		if nDeg = 180 { nDeg = -180 }
		if nDeg < 0 { nDeg += 360 }
		return nDeg

	func pointInRect px, py, aRect
		return px >= aRect[1] and px <= aRect[1] + aRect[3] and py >= aRect[2] and py <= aRect[2] + aRect[4]

	# Rendering
	#--------------------------------------------------------------------------

	func redraw
		# Full redraw : bands + elements + overlay
		computeLayout()
		oDG.setTemplate(oTpl.aData, baseDir())
		oDG.compile()
		oRend.setElements(oDG.aElDefs)
		oBasePix = new qPixmap2(nCanvasW, nCanvasH)
		oBasePix.fill(rptQColor("#6b7782"))
		oPainter = new qPainter()
		oPainter.begin(oBasePix)
		oPainter.setRenderHint(1, true)
		oPainter.setRenderHint(2, true)
		drawPaper(oPainter)
		drawRuler(oPainter)
		for b = 1 to oTpl.bandCount() { drawBand(oPainter, b) }
		oPainter.endPaint()
		refreshOverlay()

	func uiFont nPx, lBold
		oFont = new qFont("Segoe UI", 9, -1, 0)
		oFont.setPixelSize(nPx)
		if lBold { oFont.setBold(true) }
		return oFont

	func drawPaper oPainter
		# Paper background (a page shadow, the white sheet and the margins)
		nPaperW = floor(oTpl.pageWidth() * nScale)
		nPaperH = aBandTop[len(aBandTop)] + aBandPxH[len(aBandTop)] - C_D_RULERH + 8
		if len(aBandTop) = 0 { nPaperH = 100 }
		oPainter.fillRect(nPageX + 4, C_D_RULERH + 4, nPaperW, nPaperH, rptBrush("#56616b"))
		oPainter.fillRect(nPageX, C_D_RULERH, nPaperW, nPaperH, rptBrush("#ffffff"))

	func drawRuler oPainter
		nPaperW = floor(oTpl.pageWidth() * nScale)
		oPainter.fillRect(nPageX, 2, nPaperW, C_D_RULERH - 4, rptBrush("#eceff1"))
		oPainter.setFont(uiFont(9, false))
		oPainter.setPen(rptPen("#455a64", 1, 1))
		nMargin = oTpl.page(:ml)
		nMaxMM = floor(oTpl.pageWidth())
		for mm = 0 to nMaxMM {
			nX = nPageX + floor(mm * nScale)
			nRel = mm - nMargin
			if nRel % 10 = 0 {
				oPainter.drawLine(nX, 8, nX, C_D_RULERH - 4)
				if nRel >= 0 { oPainter.drawText(nX + 2, 14, "" + nRel) }
			elseif nRel % 5 = 0
				oPainter.drawLine(nX, 13, nX, C_D_RULERH - 4)
			elseif nScale >= 3.4
				oPainter.drawLine(nX, 17, nX, C_D_RULERH - 4)
			}
		}
		# Content area marks
		oPainter.setPen(rptPen("#1976d2", 1, 1))
		oPainter.drawLine(nContentX, 2, nContentX, C_D_RULERH - 3)
		nRight = nContentX + floor(oTpl.contentWidth() * nScale)
		oPainter.drawLine(nRight, 2, nRight, C_D_RULERH - 3)

	func bandColor cType
		switch cType {
			case C_BAND_REPORTHEADER	return "#6a1b9a"
			case C_BAND_PAGEHEADER		return "#1565c0"
			case C_BAND_COLUMNHEADER	return "#00838f"
			case C_BAND_GROUPHEADER		return "#2e7d32"
			case C_BAND_DETAIL		return "#455a64"
			case C_BAND_GROUPFOOTER		return "#558b2f"
			case C_BAND_REPORTFOOTER	return "#ad1457"
			case C_BAND_PAGEFOOTER		return "#ef6c00"
		}
		return "#455a64"

	func drawBand oPainter, b
		nTop = aBandTop[b]
		nH = aBandPxH[b]
		nPaperW = floor(oTpl.pageWidth() * nScale)
		nContentW = floor(oTpl.contentWidth() * nScale)
		cType = oTpl.bandType(b)
		# Margins area (tinted) and content area (white)
		oPainter.fillRect(nPageX, nTop, nPaperW, nH, rptBrush("#f1f3f4"))
		oPainter.fillRect(nContentX, nTop, nContentW, nH, rptBrush("#ffffff"))
		# Grid dots
		if lShowGrid {
			oPainter.setPen(rptPen("#90a4ae", 1, 1))
			# Dots closer than 6 pixels are only noise : show every 2nd, 3rd ... grid point (snapping still uses the grid size)
			nSkip = 1
			while nGrid * nScale * nSkip < 6 { nSkip++ }
			nStep = nGrid * nScale * nSkip
			nCols = floor(nContentW / nStep)
			nRows = floor(nH / nStep)
			for r = 0 to nRows {
				for c = 0 to nCols {
					oPainter.drawPoint(nContentX + floor(c * nStep), nTop + floor(r * nStep))
				}
			}
		}
		# Elements (clipped to the band)
		aItems = oDG.designBandItems(b)
		oPainter.save()
		oPainter.setClipRect(nContentX - 1, nTop, nContentW + 2, nH, 1)
		oPainter.translate(nContentX, nTop)
		oPainter.scale(nScale / C_RPT_UNIT, nScale / C_RPT_UNIT)
		oRend.drawItems(oPainter, aItems)
		oPainter.restore()
		# Band borders
		oPainter.setPen(rptPen("#b0bec5", 1, 1))
		oPainter.drawLine(nPageX, nTop + nH, nPageX + nPaperW, nTop + nH)
		# Gutter label
		cColor = bandColor(cType)
		if b = nBand and len(aSel) = 0 { cColor = "#d84315" }
		oPainter.fillRect(6, nTop, C_D_GUTTER - 12, nH, rptBrush(cColor))
		oPainter.setFont(uiFont(10, true))
		oPainter.setPen(rptPen("#ffffff", 1, 1))
		cTitle = oTpl.bandTitle(b)
		oPainter.save()
		oPainter.setClipRect(6, nTop, C_D_GUTTER - 12, nH, 1)
		oPainter.drawText(12, nTop + floor(nH / 2) + 4, cTitle)
		oPainter.restore()
		# Group expression hint
		if cType = C_BAND_GROUPHEADER {
			nLevel = oTpl.bandLevel(b)
			if nLevel <= oTpl.groupCount() {
				oPainter.setFont(uiFont(9, false))
				oPainter.setPen(rptPen("#90a4ae", 1, 1))
				oPainter.drawText(nContentX + nContentW - 160, nTop + nH - 3,
					"group by : " + oTpl.aData[:groups][nLevel][:expr])
			}
		}

	func refreshOverlay
		# The base design + selection handles + the drag feedback
		if isstring(oBasePix) { return }
		oOver = oBasePix.copy(0, 0, nCanvasW, nCanvasH)
		oPainter = new qPainter()
		oPainter.begin(oOver)
		oPainter.setRenderHint(1, false)
		drawSelection(oPainter)
		drawDragFeedback(oPainter)
		oPainter.endPaint()
		oCanvas.setPixmap(oOver)
		oCanvas.resize(nCanvasW, nCanvasH)

	func drawSelection oPainter
		if len(aSel) = 0 { return }
		oPainter.setBrush(new qBrush())
		for nID in aSel {
			aRect = elementRect(nID)
			if nMode = C_M_MOVE and lDragMoved { loop }
			oPainter.setPen(rptPen("#1e88e5", 1, 2))
			oPainter.drawRect(aRect[1], aRect[2], aRect[3], aRect[4])
			nAng = elementAngle(nID)
			if nAng != 0 and nAng != 180 and nMode != C_M_ROTATE {
				drawPolygon(oPainter, rotatedCorners(nID, nAng), "#90a4ae")
			}
		}
		if len(aSel) = 1 and not ( nMode = C_M_MOVE and lDragMoved ) {
			nAng = elementAngle(aSel[1])
			if nMode = C_M_ROTATE { nAng = nRotAngle }
			aRot = rotateHandlePos(aSel[1], nAng)
			oPainter.setPen(rptPen("#1e88e5", 1, 1))
			oPainter.drawLine(aRot[5], aRot[6], aRot[1], aRot[2])
			oPainter.setBrush(rptBrush("#ffffff"))
			oPainter.drawEllipse(aRot[1] - 5, aRot[2] - 5, 10, 10)
			oPainter.setBrush(new qBrush())
			aPoints = handlePoints(elementRect(aSel[1]))
			for aPoint in aPoints {
				oPainter.fillRect(aPoint[1] - 3, aPoint[2] - 3, 7, 7, rptBrush("#ffffff"))
				oPainter.setPen(rptPen("#1e88e5", 1, 1))
				oPainter.drawRect(aPoint[1] - 3, aPoint[2] - 3, 6, 6)
			}
		}

	func drawPolygon oPainter, aPts, cColor
		oPainter.setPen(rptPen(cColor, 1, 2))
		for i = 1 to 4 {
			j = i % 4 + 1
			oPainter.drawLine(aPts[i][1], aPts[i][2], aPts[j][1], aPts[j][2])
		}

	func drawDragFeedback oPainter
		switch nMode {
			case C_M_MOVE
				if lDragMoved {
					nDX = nCurX - nDownX
					nDY = nCurY - nDownY
					oPainter.setPen(rptPen("#1e88e5", 1, 2))
					for aO in aOrig {
						aRect = origRectPx(aO)
						oPainter.drawRect(aRect[1] + snapPx(nDX), aRect[2] + snapPy(nDY), aRect[3], aRect[4])
					}
				}
			case C_M_ROTATE
				drawPolygon(oPainter, rotatedCorners(aSel[1], nRotAngle), "#e53935")
				aRect = elementRect(aSel[1])
				oPainter.setPen(rptPen("#e53935", 1, 1))
				oPainter.drawText(aRect[1] + aRect[3] / 2 + 14, aRect[2] + aRect[4] / 2, "" + nRotAngle + " deg")
			case C_M_RESIZE
				aRect = resizedRect()
				oPainter.setPen(rptPen("#e53935", 1, 2))
				oPainter.drawRect(aRect[1], aRect[2], aRect[3], aRect[4])
			case C_M_RUBBER
				oPainter.setPen(rptPen("#1e88e5", 1, 3))
				oPainter.fillRect(rubberRect()[1], rubberRect()[2], rubberRect()[3], rubberRect()[4], rptBrushAlpha("#64b5f6", 60))
				oPainter.drawRect(rubberRect()[1], rubberRect()[2], rubberRect()[3], rubberRect()[4])
			case C_M_CREATE
				aRect = rubberRect()
				oPainter.setPen(rptPen("#43a047", 1, 2))
				oPainter.drawRect(aRect[1], aRect[2], aRect[3], aRect[4])
			case C_M_BANDSIZE
				oPainter.setPen(rptPen("#e53935", 1, 2))
				oPainter.drawLine(nPageX, nCurY, nPageX + floor(oTpl.pageWidth() * nScale), nCurY)
		}

	func snapPx nDelta
		# Snap a pixel movement to the grid
		if not lSnap { return nDelta }
		return floor( rptSnap(nDelta / nScale, nGrid) * nScale + 0.5 )

	func snapPy nDelta
		return snapPx(nDelta)

	func origRectPx aO
		# aO = [ id, band, x, y, w, h ] (mm) -> pixel rectangle
		return [
			nContentX + floor(aO[3] * nScale + 0.5),
			aBandTop[aO[2]] + floor(aO[4] * nScale + 0.5),
			floor(aO[5] * nScale + 0.5), floor(aO[6] * nScale + 0.5)
		]

	func rubberRect
		nX = rptMin(nDownX, nCurX)
		nY = rptMin(nDownY, nCurY)
		return [ nX, nY, fabs(nCurX - nDownX), fabs(nCurY - nDownY) ]

	# Hit testing
	#--------------------------------------------------------------------------

	func hitTest px, py
		# Returns [ kind, value ] : 1 handle (value = handle) 2 element (id) 3 band bottom edge (band)
		#                           4 band label (band) 5 band body (band) 0 nothing
		if len(aSel) = 1 {
			aRot = rotateHandlePos(aSel[1], elementAngle(aSel[1]))
			if fabs(px - aRot[1]) <= 6 and fabs(py - aRot[2]) <= 6 { return [ 1, C_H_ROTATE ] }
			aPoints = handlePoints(elementRect(aSel[1]))
			for i = 1 to 8 {
				if fabs(px - aPoints[i][1]) <= 5 and fabs(py - aPoints[i][2]) <= 5 { return [ 1, i ] }
			}
		}
		nBandIdx = bandAtY(py)
		if nBandIdx = 0 { return [ 0, 0 ] }
		# Band bottom edge
		nBottom = aBandTop[nBandIdx] + aBandPxH[nBandIdx]
		if fabs(py - nBottom) <= 3 or ( py > nBottom - 1 and py <= nBottom + C_D_BANDGAP ) { return [ 3, nBandIdx ] }
		if px < C_D_GUTTER - 6 { return [ 4, nBandIdx ] }
		# Elements : the last (top most) element first
		aIDs = oTpl.elementIDs(nBandIdx)
		nLenIDs = len(aIDs)
		for i = nLenIDs to 1 step -1 {
			if pointInRect(px, py, hitRect(elementRect(aIDs[i]))) { return [ 2, aIDs[i] ] }
		}
		return [ 5, nBandIdx ]

	func cursorForHandle nHnd
		switch nHnd {
			case C_H_TL		return Qt_SizeFDiagCursor
			case C_H_BR		return Qt_SizeFDiagCursor
			case C_H_TR		return Qt_SizeBDiagCursor
			case C_H_BL		return Qt_SizeBDiagCursor
			case C_H_T		return Qt_SizeVerCursor
			case C_H_B		return Qt_SizeVerCursor
			case C_H_L		return Qt_SizeHorCursor
			case C_H_R		return Qt_SizeHorCursor
		}
		if nHnd = C_H_ROTATE { return Qt_PointingHandCursor }
		return Qt_ArrowCursor

	# Mouse events
	#--------------------------------------------------------------------------

	func canvasPress
		oCanvas.setFocus(0)
		nX = oFilter.getx()
		nY = oFilter.gety()
		nButton = oFilter.getbutton()
		nDownX = nX
		nDownY = nY
		nCurX = nX
		nCurY = nY
		lDragMoved = false
		if nButton = 2 {
			canvasContextMenu(nX, nY)
			return
		}
		lShift = isShiftDown()
		if cTool != "select" {
			nDragBand = nearestBand(nY)
			nMode = C_M_CREATE
			refreshOverlay()
			return
		}
		aHit = hitTest(nX, nY)
		switch aHit[1] {
			case 1		# resize / rotate handle
				nHandle = aHit[2]
				if nHandle = C_H_ROTATE {
					nMode = C_M_ROTATE
					nRotAngle = elementAngle(aSel[1])
				else
					nMode = C_M_RESIZE
					aOrig = [ origGeometry(aSel[1]) ]
				}
			case 2		# element
				nID = aHit[2]
				if lShift {
					selectToggle(nID)
				elseif not isSelected(nID)
					selectOnly(nID)
				}
				nMode = C_M_MOVE
				aOrig = []
				for nSel in aSel { aOrig + origGeometry(nSel) }
				refreshProperties()
			case 3		# band edge
				nMode = C_M_BANDSIZE
				nDragBand = aHit[2]
				nOrigHeight = oTpl.bandHeight(nDragBand)
			case 4		# band label
				clearSelection()
				nBand = aHit[2]
				nMode = C_M_NONE
				refreshProperties()
			case 5		# empty area : rubber band
				if not lShift { clearSelection() }
				nBand = aHit[2]
				nMode = C_M_RUBBER
				refreshProperties()
			else
				clearSelection()
				nMode = C_M_NONE
				refreshProperties()
		}
		refreshOverlay()

	func origGeometry nID
		aPos = oTpl.findElement(nID)
		return [ nID, aPos[1], oTpl.elementProp(nID,"x"), oTpl.elementProp(nID,"y"),
			 oTpl.elementProp(nID,"w"), oTpl.elementProp(nID,"h") ]

	func isShiftDown
		return ( oFilter.getModifiers() & C_QT_SHIFT ) != 0

	func canvasMove
		nCurX = oFilter.getx()
		nCurY = oFilter.gety()
		switch nMode {
			case C_M_NONE
				updateHoverCursor()
				updateCoordinates()
				return
			case C_M_MOVE
				if not lDragMoved and ( fabs(nCurX - nDownX) > 2 or fabs(nCurY - nDownY) > 2 ) {
					lDragMoved = true
					setCursorShape(Qt_SizeAllCursor)
				}
			case C_M_ROTATE
				nRotAngle = angleFromMouse(aSel[1])
			case C_M_BANDSIZE
				nMinY = aBandTop[nDragBand] + 8
				if nCurY < nMinY { nCurY = nMinY }
		}
		updateCoordinates()
		refreshOverlay()

	func updateHoverCursor
		if cTool != "select" {
			setCursorShape(Qt_CrossCursor)
			return
		}
		aHit = hitTest(nCurX, nCurY)
		switch aHit[1] {
			case 1	setCursorShape(cursorForHandle(aHit[2]))
			case 2	setCursorShape(Qt_SizeAllCursor)
			case 3	setCursorShape(Qt_SplitVCursor)
			case 4	setCursorShape(Qt_PointingHandCursor)
			else	setCursorShape(Qt_ArrowCursor)
		}

	func pointToBandMM px, py, nBandIdx
		# Pixel position -> [ x, y ] in mm relative to the band
		return [ (px - nContentX) / nScale, (py - aBandTop[nBandIdx]) / nScale ]

	func updateCoordinates
		nB = bandAtY(nCurY)
		if nB > 0 {
			aMM = pointToBandMM(nCurX, nCurY, nB)
			cStatusText = "X: " + rptRound(aMM[1], 1) + " mm    Y: " + rptRound(aMM[2], 1) + " mm    " + oTpl.bandTitle(nB)
		else
			cStatusText = ""
		}
		showStatus(cStatusText)

	func canvasRelease
		nCurX = oFilter.getx()
		nCurY = oFilter.gety()
		nOldMode = nMode
		nMode = C_M_NONE
		switch nOldMode {
			case C_M_MOVE
				if lDragMoved { commitMove() }
				setCursorShape(Qt_ArrowCursor)
			case C_M_RESIZE
				commitResize()
			case C_M_ROTATE
				commitRotate()
			case C_M_RUBBER
				commitRubber()
			case C_M_CREATE
				commitCreate()
			case C_M_BANDSIZE
				commitBandSize()
		}
		lDragMoved = false
		refreshProperties()
		refreshOverlay()

	func commitRotate
		nRotAngle = angleFromMouse(aSel[1])
		if nRotAngle = elementAngle(aSel[1]) { return }
		pushUndo()
		oTpl.setElementProp(aSel[1], "rotate", nRotAngle)
		redraw()

	func commitMove
		nDX = snapPx(nCurX - nDownX) / nScale
		nDY = snapPx(nCurY - nDownY) / nScale
		if nDX = 0 and nDY = 0 { return }
		pushUndo()
		for aO in aOrig {
			nID = aO[1]
			# New absolute position -> target band
			nNewTopPx = aBandTop[aO[2]] + (aO[4] + nDY) * nScale
			nTarget = nearestBand(floor(nNewTopPx + 3))
			nNewY = (nNewTopPx - aBandTop[nTarget]) / nScale
			if nTarget != aO[2] { oTpl.moveElementToBand(nID, nTarget) }
			oTpl.setElementProp(nID, "x", rptRound(rptMax(aO[3] + nDX, 0), 2))
			oTpl.setElementProp(nID, "y", rptRound(rptMax(nNewY, 0), 2))
		}
		nBand = oTpl.elementBand(aSel[1])
		redraw()
		refreshStructure()

	func resizedRect
		# The rectangle (pixels) of the element being resized
		aRect = origRectPx(aOrig[1])
		nLeftEdge = aRect[1]
		nT = aRect[2]
		nR = aRect[1] + aRect[3]
		nB = aRect[2] + aRect[4]
		nDX = nCurX - nDownX
		nDY = nCurY - nDownY
		if find([ C_H_TL, C_H_L, C_H_BL ], nHandle) > 0 { nLeftEdge += nDX }
		if find([ C_H_TR, C_H_R, C_H_BR ], nHandle) > 0 { nR += nDX }
		if find([ C_H_TL, C_H_T, C_H_TR ], nHandle) > 0 { nT += nDY }
		if find([ C_H_BL, C_H_B, C_H_BR ], nHandle) > 0 { nB += nDY }
		if nR < nLeftEdge { nTmp = nLeftEdge nLeftEdge = nR nR = nTmp }
		if nB < nT { nTmp = nT nT = nB nB = nTmp }
		return [ nLeftEdge, nT, nR - nLeftEdge, nB - nT ]

	func commitResize
		if len(aOrig) = 0 { return }
		aRect = resizedRect()
		nID = aOrig[1][1]
		nBandIdx = aOrig[1][2]
		nNewX = snapValue( (aRect[1] - nContentX) / nScale )
		nNewY = snapValue( (aRect[2] - aBandTop[nBandIdx]) / nScale )
		nNewW = snapValue( aRect[3] / nScale )
		nNewH = snapValue( aRect[4] / nScale )
		cType = oTpl.elementType(nID)
		if cType != C_EL_LINE {
			nNewW = rptMax(nNewW, 1)
			nNewH = rptMax(nNewH, 1)
		}
		if nNewX = aOrig[1][3] and nNewY = aOrig[1][4] and nNewW = aOrig[1][5] and nNewH = aOrig[1][6] { return }
		pushUndo()
		oTpl.setElementProp(nID, "x", rptMax(nNewX, 0))
		oTpl.setElementProp(nID, "y", rptMax(nNewY, 0))
		oTpl.setElementProp(nID, "w", nNewW)
		oTpl.setElementProp(nID, "h", nNewH)
		redraw()

	func commitRubber
		aRect = rubberRect()
		for b = 1 to oTpl.bandCount() {
			for nID in oTpl.elementIDs(b) {
				aER = elementRect(nID)
				if aER[1] < aRect[1] + aRect[3] and aER[1] + aER[3] > aRect[1] and
				   aER[2] < aRect[2] + aRect[4] and aER[2] + aER[4] > aRect[2] {
					if find(aSel, nID) = 0 { aSel + nID }
				}
			}
		}
		if len(aSel) > 0 { nBand = oTpl.elementBand(aSel[1]) }

	func commitCreate
		aRect = rubberRect()
		nBandIdx = nDragBand
		if nBandIdx = 0 { cTool = "select" return }
		lClick = ( aRect[3] < 4 and aRect[4] < 4 )
		aMM = pointToBandMM(aRect[1], aRect[2], nBandIdx)
		nNewX = rptMax(snapValue(aMM[1]), 0)
		nNewY = rptMax(snapValue(aMM[2]), 0)
		nNewW = snapValue(aRect[3] / nScale)
		nNewH = snapValue(aRect[4] / nScale)
		aProps = [ :x = nNewX, :y = nNewY ]
		cTypeName = cTool
		cType = elementTypeForTool(cTool)
		if lClick {
			aSize = toolSize(cTool, cType)
			nNewW = aSize[1]
			nNewH = aSize[2]
		}
		if cType != C_EL_LINE {
			nNewW = rptMax(nNewW, 2)
			nNewH = rptMax(nNewH, 2)
		}
		aProps + [ :w, nNewW ]
		aProps + [ :h, nNewH ]
		for aPair in initialProps(cTool) { aProps + aPair }
		pushUndo()
		nID = oTpl.addElementTo(nBandIdx, cType, aProps)
		selectOnly(nID)
		cTool = "select"
		setCursorShape(Qt_ArrowCursor)
		updateToolButtons()
		redraw()
		refreshStructure()

	func elementTypeForTool cToolName
		switch cToolName {
			case "text"	return C_EL_TEXT
			case "line"	return C_EL_LINE
			case "shape"	return C_EL_SHAPE
			case "ellipse"	return C_EL_SHAPE
			case "image"	return C_EL_IMAGE
			case "barcode"	return C_EL_BARCODE
			case "qr"	return C_EL_BARCODE
			case "chart"	return C_EL_CHART
			case "crosstab"	return C_EL_CROSSTAB
			case "subreport"	return C_EL_SUBREPORT
		}
		return C_EL_TEXT

	func defaultSize cType
		switch cType {
			case C_EL_TEXT		return [ 40, 6 ]
			case C_EL_LINE		return [ 40, 0 ]
			case C_EL_SHAPE		return [ 30, 15 ]
			case C_EL_IMAGE		return [ 30, 30 ]
			case C_EL_BARCODE	return [ 50, 14 ]
			case C_EL_CHART		return [ 90, 60 ]
			case C_EL_CROSSTAB	return [ 120, 35 ]
			case C_EL_SUBREPORT	return [ 120, 30 ]
		}
		return [ 30, 6 ]

	func toolSize cToolName, cType
		if cToolName = "qr" { return [ 30, 30 ] }
		return defaultSize(cType)

	func initialProps cToolName
		# Extra properties of new elements
		switch cToolName {
			case "qr"
				return [ :kind = "qr", :showtext = 0, :data = "https://ring-lang.github.io" ]
			case "ellipse"
				return [ :shape = "ellipse" ]
			case "text"
				return [ :text = "Text", :name = oTpl.uniqueName("text") ]
		}
		return []

	func commitBandSize
		nNewH = (nCurY - aBandTop[nDragBand]) / nScale
		nNewH = rptMax(rptSnap(nNewH, 0.5), 1)
		if nNewH = nOrigHeight { return }
		pushUndo()
		oTpl.setBandHeight(nDragBand, nNewH)
		redraw()

	# Double click : edit the text of a text element or open the properties
	#--------------------------------------------------------------------------

	func canvasDoubleClick
		nX = oFilter.getx()
		nY = oFilter.gety()
		aHit = hitTest(nX, nY)
		nMode = C_M_NONE
		if aHit[1] = 2 {
			selectOnly(aHit[2])
			refreshOverlay()
			refreshProperties()
			editElementContent()
		elseif aHit[1] = 4 or aHit[1] = 3
			clearSelection()
			nBand = aHit[2]
			refreshProperties()
			refreshOverlay()
		}

	# Keyboard / Wheel
	#--------------------------------------------------------------------------

	func canvasKey
		nKey = oFilter.getKeyCode()
		lShift = isShiftDown()
		nStep = nGrid
		if nStep <= 0 { nStep = 0.5 }
		if lShift { nStep = nStep * 5 }
		switch nKey {
			case Qt_Key_Delete		deleteAction()
			case Qt_Key_Backspace		deleteAction()
			case Qt_Key_Left		nudge(-nStep, 0)
			case Qt_Key_Right		nudge(nStep, 0)
			case Qt_Key_Up			nudge(0, -nStep)
			case Qt_Key_Down		nudge(0, nStep)
			case Qt_Key_Escape
				cTool = "select"
				clearSelection()
				updateToolButtons()
				refreshAll()
		}

	func nudge nDX, nDY
		if len(aSel) = 0 { return }
		pushUndo()
		for nID in aSel {
			oTpl.setElementProp(nID, "x", rptRound(rptMax(oTpl.elementProp(nID,"x") + nDX, 0), 2))
			oTpl.setElementProp(nID, "y", rptRound(rptMax(oTpl.elementProp(nID,"y") + nDY, 0), 2))
		}
		redraw()
		refreshProperties()

	func canvasWheel
		nDelta = oFilter.getWheelDelta()
		if ( oFilter.getModifiers() & C_QT_CTRL ) != 0 {
			if nDelta > 0 { zoomIn() else zoomOut() }
		}

	# Zoom
	#--------------------------------------------------------------------------

	func setZoom nValue
		nZoom = rptClamp(nValue, 0.25, 4)
		redraw()
		updateZoomLabel()

	func zoomIn
		setZoom(nZoom * 1.25)

	func zoomOut
		setZoom(nZoom / 1.25)

	func zoomReset
		setZoom(1)

	func zoomFitWidth
		nAvail = oScroll.width() - 30
		nNeeded = C_D_GUTTER + oTpl.pageWidth() * 96 / 25.4 + C_D_PAD
		setZoom(nAvail / nNeeded)
