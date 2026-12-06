# Draws the icon of the designer : reportdesigner.png (256 x 256)
#	ring makeicon.ring
load "guilib.ring"
load "reportlib.ring"
load "designer/dutils.ring"

new qApp {
	nSize = 256
	oPix = new qPixmap2(nSize, nSize)
	oPix.fill(rptQColorAlpha("#000000", 0))
	oPaint = new qPainter()
	oPaint.begin(oPix)
	oPaint.setRenderHint(1, true)
	oPaint.setRenderHint(2, true)
	oPaint.setPen(new qPen())

	# rounded background
	oPaint.setBrush(rptBrush("#283593"))
	oPaint.setPen(rptPen("#1a237e", 4, 1))
	oPaint.drawRoundedRect(8, 8, 240, 240, 44, 44, 0)

	# the page
	oPaint.setBrush(rptBrush("#ffffff"))
	oPaint.setPen(rptPen("#c5cae9", 2, 1))
	oPaint.drawRect(62, 34, 150, 188)

	# the bands : a coloured gutter and the content of each band
	aBands = [ [ 34, 54, "#6a1b9a" ], [ 90, 20, "#00838f" ], [ 114, 62, "#455a64" ], [ 180, 42, "#ef6c00" ] ]
	oPaint.setPen(rptPen("#ffffff", 1, 0))
	for aBand in aBands {
		oPaint.fillRect(62, aBand[1], 18, aBand[2] - 2, rptBrush(aBand[3]))
	}
	# header : a title block
	oPaint.fillRect(88, 40, 112, 32, rptBrush("#3949ab"))
	oPaint.fillRect(94, 47, 60, 7, rptBrush("#ffffff"))
	oPaint.fillRect(94, 58, 40, 5, rptBrush("#9fa8da"))
	# column header
	oPaint.fillRect(88, 92, 112, 14, rptBrush("#b2dfdb"))
	# detail rows
	for nRow = 0 to 3 {
		nY = 120 + nRow * 14
		oPaint.fillRect(88, nY, 40, 6, rptBrush("#90a4ae"))
		oPaint.fillRect(150, nY, 50, 6, rptBrush("#cfd8dc"))
	}
	# footer : a small bar chart
	oPaint.fillRect(94, 206, 10, 10, rptBrush("#ffb74d"))
	oPaint.fillRect(108, 198, 10, 18, rptBrush("#fb8c00"))
	oPaint.fillRect(122, 190, 10, 26, rptBrush("#ef6c00"))

	# a selected element with its handles (the "designer" part)
	oPaint.setBrush(new qBrush())
	oPaint.setPen(rptPen("#00b0ff", 3, 2))
	oPaint.drawRect(84, 112, 124, 62)
	oPaint.setBrush(rptBrush("#ffffff"))
	oPaint.setPen(rptPen("#00b0ff", 3, 1))
	for aPoint in [ [84, 112], [208, 112], [84, 174], [208, 174], [146, 112], [146, 174] ] {
		oPaint.drawRect(aPoint[1] - 7, aPoint[2] - 7, 14, 14)
	}
	oPaint.endPaint()
	oPix.save("reportdesigner.png", "PNG", 100)
	see "reportdesigner.png created" + nl
}
