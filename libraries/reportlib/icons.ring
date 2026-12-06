/*
**	Project : Ring Report Designer
**	File    : libraries/reportlib/icons.ring
**	Purpose : Toolbar icons drawn by code (no image files are needed)
*/

$aRptIconNames = []
$aRptIcons = []

C_ICON_DARK   = "#2c3e50"
C_ICON_BLUE   = "#2980b9"
C_ICON_RED    = "#c0392b"
C_ICON_GREEN  = "#27ae60"
C_ICON_ORANGE = "#e67e22"
C_ICON_LIGHT  = "#ecf0f1"

func rptIcon cName
	# Returns a qIcon (cached)
	nPos = find($aRptIconNames, cName)
	if nPos > 0 { return $aRptIcons[nPos] }
	oPix = new qPixmap2(32, 32)
	oPix.fill(rptQColorAlpha("#000000", 0))
	oPainter = new qPainter()
	oPainter.begin(oPix)
	oPainter.setRenderHint(1, true)
	rptDrawIcon(oPainter, cName)
	oPainter.endPaint()
	oIcon = new qIcon(oPix)
	$aRptIconNames + cName
	$aRptIcons + oIcon
	return oIcon

func rptIconPen oP, cColor, nWidth
	oPen = new qPen()
	oPen.setColor(rptQColor(cColor))
	oPen.setWidth(nWidth)
	oPen.setCapStyle(0x20)		# round
	oPen.setJoinStyle(0x80)		# round
	oP.setPen(oPen)

func rptIconFill oP, cColor
	oBrush = new qBrush()
	oBrush.setStyle(1)
	oBrush.setColor(rptQColor(cColor))
	oP.setBrush(oBrush)

func rptIconNoFill oP
	oP.setBrush(new qBrush())

func rptIconPoly oP, aPoints, cLine, cFill
	if cFill != "" { rptIconFill(oP, cFill) else rptIconNoFill(oP) }
	rptIconPen(oP, cLine, 2)
	oP.drawPolygon(aPoints, 0)

func rptIconText oP, cText, nSize, cColor, x, y
	oFont = new qFont("Arial", 10, -1, 0)
	oFont.setPixelSize(nSize)
	oFont.setBold(true)
	oP.setFont(oFont)
	rptIconPen(oP, cColor, 1)
	oP.drawText(x, y, cText)

func rptIconPage oP, cFill
	rptIconPoly(oP, [[7,3],[19,3],[25,9],[25,29],[7,29]], C_ICON_DARK, cFill)
	rptIconPen(oP, C_ICON_DARK, 2)
	oP.drawLine(19, 3, 19, 9)
	oP.drawLine(19, 9, 25, 9)

func rptIconArrow oP, x1, y1, x2, y2, cColor
	rptIconPen(oP, cColor, 3)
	oP.drawLine(x1, y1, x2, y2)

func rptDrawIcon oP, cName
	switch cName {
		case "new"
			rptIconPage(oP, "#ffffff")
		case "open"
			rptIconPoly(oP, [[3,8],[12,8],[14,11],[27,11],[27,26],[3,26]], C_ICON_DARK, "#f1c40f")
		case "save"
			rptIconPoly(oP, [[4,4],[24,4],[28,8],[28,28],[4,28]], C_ICON_DARK, C_ICON_BLUE)
			rptIconPoly(oP, [[9,4],[22,4],[22,13],[9,13]], C_ICON_DARK, "#ffffff")
			rptIconPoly(oP, [[9,19],[23,19],[23,28],[9,28]], C_ICON_DARK, C_ICON_LIGHT)
		case "print"
			rptIconPoly(oP, [[9,4],[23,4],[23,11],[9,11]], C_ICON_DARK, "#ffffff")
			rptIconPoly(oP, [[3,11],[29,11],[29,23],[3,23]], C_ICON_DARK, "#95a5a6")
			rptIconPoly(oP, [[9,18],[23,18],[23,28],[9,28]], C_ICON_DARK, "#ffffff")
		case "pdf"
			rptIconPage(oP, "#ffffff")
			rptIconFill(oP, C_ICON_RED)
			rptIconPen(oP, C_ICON_RED, 1)
			oP.drawRect(5, 15, 22, 9)
			rptIconText(oP, "PDF", 9, "#ffffff", 7, 23)
		case "undo"
			rptIconPen(oP, C_ICON_DARK, 3)
			oP.drawLine(8, 12, 22, 12)
			oP.drawLine(22, 12, 26, 18)
			oP.drawLine(26, 18, 22, 25)
			oP.drawLine(22, 25, 12, 25)
			rptIconPoly(oP, [[4,12],[12,6],[12,18]], C_ICON_DARK, C_ICON_DARK)
		case "redo"
			rptIconPen(oP, C_ICON_DARK, 3)
			oP.drawLine(24, 12, 10, 12)
			oP.drawLine(10, 12, 6, 18)
			oP.drawLine(6, 18, 10, 25)
			oP.drawLine(10, 25, 20, 25)
			rptIconPoly(oP, [[28,12],[20,6],[20,18]], C_ICON_DARK, C_ICON_DARK)
		case "copy"
			rptIconPoly(oP, [[4,4],[18,4],[18,22],[4,22]], C_ICON_DARK, "#ffffff")
			rptIconPoly(oP, [[12,10],[26,10],[26,28],[12,28]], C_ICON_DARK, "#ecf0f1")
		case "paste"
			rptIconPoly(oP, [[5,6],[27,6],[27,29],[5,29]], C_ICON_DARK, "#f39c12")
			rptIconPoly(oP, [[11,3],[21,3],[21,9],[11,9]], C_ICON_DARK, "#95a5a6")
			rptIconPoly(oP, [[10,13],[24,13],[24,26],[10,26]], C_ICON_DARK, "#ffffff")
		case "cut"
			rptIconPen(oP, C_ICON_DARK, 2)
			oP.drawLine(10, 4, 21, 20)
			oP.drawLine(22, 4, 11, 20)
			rptIconNoFill(oP)
			rptIconPen(oP, C_ICON_RED, 2)
			oP.drawEllipse(5, 20, 8, 8)
			oP.drawEllipse(19, 20, 8, 8)
		case "delete"
			rptIconPen(oP, C_ICON_RED, 4)
			oP.drawLine(8, 8, 24, 24)
			oP.drawLine(24, 8, 8, 24)
		case "close"
			rptIconPen(oP, C_ICON_DARK, 3)
			oP.drawLine(8, 8, 24, 24)
			oP.drawLine(24, 8, 8, 24)
		case "select"
			rptIconPoly(oP, [[8,4],[8,25],[13,20],[17,28],[20,27],[16,19],[23,19]], C_ICON_DARK, "#ffffff")
		case "text"
			rptIconText(oP, "T", 28, C_ICON_DARK, 8, 27)
		case "line"
			rptIconPen(oP, C_ICON_DARK, 3)
			oP.drawLine(5, 26, 27, 6)
			rptIconFill(oP, C_ICON_BLUE)
			oP.drawEllipse(3, 24, 5, 5)
			oP.drawEllipse(24, 3, 5, 5)
		case "rect"
			rptIconPoly(oP, [[5,8],[27,8],[27,24],[5,24]], C_ICON_DARK, "#aed6f1")
		case "ellipse"
			rptIconFill(oP, "#abebc6")
			rptIconPen(oP, C_ICON_DARK, 2)
			oP.drawEllipse(4, 7, 24, 18)
		case "image"
			rptIconPoly(oP, [[3,6],[29,6],[29,26],[3,26]], C_ICON_DARK, "#d6eaf8")
			rptIconPoly(oP, [[5,24],[12,13],[17,20],[21,15],[27,24]], C_ICON_GREEN, C_ICON_GREEN)
			rptIconFill(oP, C_ICON_ORANGE)
			rptIconPen(oP, C_ICON_ORANGE, 1)
			oP.drawEllipse(20, 8, 5, 5)
		case "qr"
			rptIconPen(oP, C_ICON_DARK, 2)
			oP.setBrush(new qBrush())
			for aPos in [ [4,4], [20,4], [4,20] ] { oP.drawRect(aPos[1], aPos[2], 8, 8) }
			rptIconFill(oP, C_ICON_DARK)
			for aPos in [ [6,6], [22,6], [6,22] ] { oP.drawRect(aPos[1], aPos[2], 4, 4) }
			for aPos in [ [16,16], [22,16], [16,22], [26,22], [22,26], [26,26] ] { oP.drawRect(aPos[1], aPos[2], 3, 3) }
		case "subreport"
			rptIconPen(oP, C_ICON_DARK, 1)
			rptIconFill(oP, "#ffffff")
			oP.drawRect(4, 4, 24, 24)
			rptIconFill(oP, C_ICON_BLUE)
			oP.drawRect(8, 9, 16, 4)
			rptIconFill(oP, "#eceff1")
			oP.drawRect(8, 14, 16, 4)
			oP.drawRect(8, 19, 16, 4)
		case "crosstab"
			rptIconPen(oP, C_ICON_DARK, 1)
			rptIconFill(oP, C_ICON_BLUE)
			oP.drawRect(4, 5, 24, 5)
			rptIconFill(oP, "#ffffff")
			oP.drawRect(4, 10, 8, 17)
			oP.drawRect(12, 10, 8, 17)
			oP.drawRect(20, 10, 8, 17)
			oP.drawLine(4, 18, 28, 18)
		case "chart"
			rptIconPen(oP, C_ICON_DARK, 1)
			rptIconFill(oP, C_ICON_BLUE)
			oP.drawRect(5, 16, 5, 11)
			rptIconFill(oP, C_ICON_ORANGE)
			oP.drawRect(13, 8, 5, 19)
			rptIconFill(oP, C_ICON_GREEN)
			oP.drawRect(21, 12, 5, 15)
			oP.drawLine(3, 28, 29, 28)
		case "barcode"
			rptIconFill(oP, C_ICON_DARK)
			rptIconPen(oP, C_ICON_DARK, 1)
			aX = [4,7,9,13,15,18,21,23,26]
			aW = [2,1,3,1,2,2,1,3,2]
			nLenX = len(aX)
			for i = 1 to nLenX { oP.drawRect(aX[i], 5, aW[i], 22) }
		case "grid"
			rptIconPen(oP, C_ICON_DARK, 1)
			for i = 0 to 4 {
				oP.drawLine(4 + i * 6, 4, 4 + i * 6, 28)
				oP.drawLine(4, 4 + i * 6, 28, 4 + i * 6)
			}
		case "zoomin"
			rptIconNoFill(oP)
			rptIconPen(oP, C_ICON_DARK, 3)
			oP.drawEllipse(4, 4, 17, 17)
			oP.drawLine(18, 18, 27, 27)
			rptIconPen(oP, C_ICON_BLUE, 2)
			oP.drawLine(8, 12, 17, 12)
			oP.drawLine(12, 8, 12, 17)
		case "zoomout"
			rptIconNoFill(oP)
			rptIconPen(oP, C_ICON_DARK, 3)
			oP.drawEllipse(4, 4, 17, 17)
			oP.drawLine(18, 18, 27, 27)
			rptIconPen(oP, C_ICON_BLUE, 2)
			oP.drawLine(8, 12, 17, 12)
		case "fitwidth"
			rptIconPoly(oP, [[9,4],[23,4],[23,28],[9,28]], C_ICON_DARK, "#ffffff")
			rptIconArrow(oP, 3, 16, 29, 16, C_ICON_BLUE)
			rptIconPoly(oP, [[3,16],[8,12],[8,20]], C_ICON_BLUE, C_ICON_BLUE)
			rptIconPoly(oP, [[29,16],[24,12],[24,20]], C_ICON_BLUE, C_ICON_BLUE)
		case "fitpage"
			rptIconNoFill(oP)
			rptIconPen(oP, C_ICON_BLUE, 3)
			oP.drawLine(4, 11, 4, 4)	oP.drawLine(4, 4, 11, 4)
			oP.drawLine(21, 4, 28, 4)	oP.drawLine(28, 4, 28, 11)
			oP.drawLine(4, 21, 4, 28)	oP.drawLine(4, 28, 11, 28)
			oP.drawLine(21, 28, 28, 28)	oP.drawLine(28, 28, 28, 21)
			rptIconPoly(oP, [[10,9],[22,9],[22,23],[10,23]], C_ICON_DARK, "#ffffff")
		case "first"
			rptIconPoly(oP, [[26,6],[12,16],[26,26]], C_ICON_DARK, C_ICON_BLUE)
			rptIconArrow(oP, 7, 6, 7, 26, C_ICON_DARK)
		case "prev"
			rptIconPoly(oP, [[22,6],[8,16],[22,26]], C_ICON_DARK, C_ICON_BLUE)
		case "next"
			rptIconPoly(oP, [[10,6],[24,16],[10,26]], C_ICON_DARK, C_ICON_BLUE)
		case "last"
			rptIconPoly(oP, [[6,6],[20,16],[6,26]], C_ICON_DARK, C_ICON_BLUE)
			rptIconArrow(oP, 25, 6, 25, 26, C_ICON_DARK)
		case "single"
			rptIconPoly(oP, [[9,4],[23,4],[23,28],[9,28]], C_ICON_DARK, "#ffffff")
		case "facing"
			rptIconPoly(oP, [[3,6],[15,6],[15,26],[3,26]], C_ICON_DARK, "#ffffff")
			rptIconPoly(oP, [[17,6],[29,6],[29,26],[17,26]], C_ICON_DARK, "#ffffff")
		case "allpages"
			for i = 0 to 2 {
				rptIconPoly(oP, [[3 + i*10,4],[11 + i*10,4],[11 + i*10,13],[3 + i*10,13]], C_ICON_DARK, "#ffffff")
				rptIconPoly(oP, [[3 + i*10,18],[11 + i*10,18],[11 + i*10,27],[3 + i*10,27]], C_ICON_DARK, "#ffffff")
			}
		case "portrait"
			rptIconPoly(oP, [[9,4],[23,4],[23,28],[9,28]], C_ICON_DARK, "#ffffff")
		case "landscape"
			rptIconPoly(oP, [[4,9],[28,9],[28,23],[4,23]], C_ICON_DARK, "#ffffff")
		case "preview"
			rptIconPoly(oP, [[4,3],[18,3],[18,21],[4,21]], C_ICON_DARK, "#ffffff")
			rptIconNoFill(oP)
			rptIconPen(oP, C_ICON_BLUE, 3)
			oP.drawEllipse(13, 12, 12, 12)
			oP.drawLine(23, 22, 29, 28)
		case "front"
			rptIconPoly(oP, [[4,4],[20,4],[20,20],[4,20]], C_ICON_DARK, "#d5dbdb")
			rptIconPoly(oP, [[12,12],[28,12],[28,28],[12,28]], C_ICON_DARK, C_ICON_BLUE)
		case "back"
			rptIconPoly(oP, [[12,12],[28,12],[28,28],[12,28]], C_ICON_DARK, "#d5dbdb")
			rptIconPoly(oP, [[4,4],[20,4],[20,20],[4,20]], C_ICON_DARK, C_ICON_BLUE)
		case "alignleft"
			rptIconArrow(oP, 4, 4, 4, 28, C_ICON_DARK)
			rptIconPoly(oP, [[8,8],[26,8],[26,14],[8,14]], C_ICON_DARK, C_ICON_BLUE)
			rptIconPoly(oP, [[8,18],[18,18],[18,24],[8,24]], C_ICON_DARK, C_ICON_BLUE)
		case "alignright"
			rptIconArrow(oP, 28, 4, 28, 28, C_ICON_DARK)
			rptIconPoly(oP, [[6,8],[24,8],[24,14],[6,14]], C_ICON_DARK, C_ICON_BLUE)
			rptIconPoly(oP, [[14,18],[24,18],[24,24],[14,24]], C_ICON_DARK, C_ICON_BLUE)
		case "aligntop"
			rptIconArrow(oP, 4, 4, 28, 4, C_ICON_DARK)
			rptIconPoly(oP, [[8,8],[14,8],[14,26],[8,26]], C_ICON_DARK, C_ICON_BLUE)
			rptIconPoly(oP, [[18,8],[24,8],[24,18],[18,18]], C_ICON_DARK, C_ICON_BLUE)
		case "alignbottom"
			rptIconArrow(oP, 4, 28, 28, 28, C_ICON_DARK)
			rptIconPoly(oP, [[8,6],[14,6],[14,24],[8,24]], C_ICON_DARK, C_ICON_BLUE)
			rptIconPoly(oP, [[18,14],[24,14],[24,24],[18,24]], C_ICON_DARK, C_ICON_BLUE)
		case "aligncenter"
			rptIconArrow(oP, 16, 3, 16, 29, C_ICON_DARK)
			rptIconPoly(oP, [[6,8],[26,8],[26,14],[6,14]], C_ICON_DARK, C_ICON_BLUE)
			rptIconPoly(oP, [[10,18],[22,18],[22,24],[10,24]], C_ICON_DARK, C_ICON_BLUE)
		case "data"
			rptIconFill(oP, "#aed6f1")
			rptIconPen(oP, C_ICON_DARK, 2)
			oP.drawRect(6, 7, 20, 18)
			oP.drawEllipse(6, 3, 20, 8)
			oP.drawEllipse(6, 21, 20, 8)
			rptIconFill(oP, "#aed6f1")
			oP.drawRect(7, 8, 18, 17)
			oP.drawEllipse(6, 3, 20, 8)
		case "groups"
			rptIconText(oP, "{ }", 22, C_ICON_DARK, 4, 24)
		case "params"
			rptIconText(oP, "@", 26, C_ICON_DARK, 3, 25)
		case "settings"
			rptIconNoFill(oP)
			rptIconPen(oP, C_ICON_DARK, 3)
			oP.drawEllipse(9, 9, 14, 14)
			for i = 0 to 7 {
				nA = i * 0.7853981
				oP.drawLine(16 + cos(nA)*9, 16 + sin(nA)*9, 16 + cos(nA)*13, 16 + sin(nA)*13)
			}
		case "bands"
			rptIconPoly(oP, [[4,4],[28,4],[28,10],[4,10]], C_ICON_DARK, "#aed6f1")
			rptIconPoly(oP, [[4,12],[28,12],[28,20],[4,20]], C_ICON_DARK, "#ffffff")
			rptIconPoly(oP, [[4,22],[28,22],[28,28],[4,28]], C_ICON_DARK, "#aed6f1")
		case "snap"
			rptIconFill(oP, C_ICON_DARK)
			rptIconPen(oP, C_ICON_DARK, 1)
			for i = 0 to 2 { for j = 0 to 2 { oP.drawEllipse(5 + i*9, 5 + j*9, 4, 4) } }
			rptIconPen(oP, C_ICON_RED, 3)
			oP.drawLine(20, 20, 28, 28)
		case "help"
			rptIconText(oP, "?", 28, C_ICON_BLUE, 10, 27)
		case "export"
			rptIconPage(oP, "#ffffff")
			rptIconArrow(oP, 16, 14, 16, 26, C_ICON_GREEN)
			rptIconPoly(oP, [[10,22],[22,22],[16,29]], C_ICON_GREEN, C_ICON_GREEN)
		else
			rptIconPoly(oP, [[6,6],[26,6],[26,26],[6,26]], C_ICON_DARK, "#ffffff")
	}
