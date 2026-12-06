# Draws the sample images (logo, banner, avatars, product pictures) with QPainter.
# Run from this folder :  ring make_assets.ring
load "guilib.ring"
load "reportlib.ring"

new qApp {
	makeLogo()
	makeBanner()
	aAvatarColors = [ ["#ff9a8b","#ff6a88"], ["#84fab0","#8fd3f4"], ["#a18cd1","#fbc2eb"],
			  ["#fccb90","#d57eeb"], ["#43e97b","#38f9d7"], ["#fa709a","#fee140"] ]
	nLenAvatarColors = len(aAvatarColors)
	for i = 1 to nLenAvatarColors {
		makeAvatar("images/avatar" + i + ".png", aAvatarColors[i][1], aAvatarColors[i][2], i)
	}
	aProductColors = [ ["#e0eafc","#cfdef3"], ["#fdfbfb","#ebedee"], ["#ffecd2","#fcb69f"],
			   ["#d4fc79","#96e6a1"], ["#c3cfe2","#f5f7fa"], ["#f6d365","#fda085"] ]
	nLenProductColors = len(aProductColors)
	for i = 1 to nLenProductColors {
		makeProduct("images/product" + i + ".png", aProductColors[i][1], aProductColors[i][2], i)
	}
	see "Images created in images/" + nl
}

func newCanvas nW, nH, cColor1, cColor2
	oPix = new qPixmap2(nW, nH)
	oPix.fill(rptQColorAlpha("#000000", 0))
	oP = new qPainter()
	oP.begin(oPix)
	oP.setRenderHint(1, true)
	oP.setRenderHint(2, true)
	if cColor1 != "" { gradient(oP, 0, 0, nW, nH, cColor1, cColor2) }
	return [ oPix, oP ]

func gradient oP, x, y, w, h, cColor1, cColor2
	aA = rptColorToRGB(cColor1)
	aB = rptColorToRGB(cColor2)
	for i = 0 to h - 1 {
		t = i / h
		cColor = rptRGBToColor(floor(aA[1] + (aB[1]-aA[1])*t), floor(aA[2] + (aB[2]-aA[2])*t), floor(aA[3] + (aB[3]-aA[3])*t))
		oBrush = new qBrush()
		oBrush.setStyle(1)
		oBrush.setColor(rptQColor(cColor))
		oP.fillRect(x, y + i, w, 1, oBrush)
	}

func finish aCanvas, cFile
	aCanvas[2].endPaint()
	aCanvas[1].save(cFile, "PNG", 100)

func makeLogo
	aC = newCanvas(256, 256, "", "")
	oP = aC[2]
	oClip = new qPainterPath()
	oClip.addRoundedRect(8, 8, 240, 240, 56, 56, 0)
	oP.setClipPath(oClip, 1)
	gradient(oP, 0, 0, 256, 256, "#00c6ff", "#0072ff")
	oP.setClipping(false)
	rptIconPen(oP, "#ffffff", 14)
	oP.setBrush(new qBrush())
	oP.drawEllipse(62, 62, 132, 132)
	oP.setOpacity(0.9)
	rptIconFill(oP, "#ffffff")
	oP.setPen(noPen())
	oP.drawRoundedRect(112, 112, 32, 32, 8, 8, 0)
	finish(aC, "images/logo.png")

func makeBanner
	aC = newCanvas(1800, 360, "#0f2027", "#2c5364")
	oP = aC[2]
	oP.setPen(noPen())
	for i = 1 to 9 {
		oP.setOpacity(0.07 + (i % 3) * 0.04)
		rptIconFill(oP, "#4facfe")
		oP.drawEllipse(i * 200 - 260, 40 + (i % 4) * 50 - 120, 260 + i * 12, 260 + i * 12)
	}
	oP.setOpacity(0.12)
	rptIconFill(oP, "#ffffff")
	for i = 1 to 14 { oP.drawRect(i * 130 - 40, 0, 6, 360) }
	finish(aC, "images/banner.png")

func makeAvatar cFile, cColor1, cColor2, nSeed
	aC = newCanvas(300, 300, cColor1, cColor2)
	oP = aC[2]
	oP.setPen(noPen())
	rptIconFill(oP, "#ffffff")
	oP.setOpacity(0.92)
	oP.drawEllipse(100, 55, 100, 100)		# head
	oP.drawEllipse(50, 175, 200, 200)		# shoulders
	if nSeed % 2 = 0 {
		oP.setOpacity(0.45)
		rptIconFill(oP, cColor2)
		oP.drawEllipse(92, 45, 116, 70)		# hair
	}
	finish(aC, cFile)

func makeProduct cFile, cColor1, cColor2, nKind
	aC = newCanvas(500, 500, cColor1, cColor2)
	oP = aC[2]
	oP.setPen(noPen())
	# soft floor shadow
	oP.setOpacity(0.14)
	rptIconFill(oP, "#000000")
	oP.drawEllipse(110, 395, 280, 36)
	oP.setOpacity(1)
	switch nKind {
		case 1	# laptop
			rptIconFill(oP, "#37474f")
			oP.drawRoundedRect(120, 150, 260, 175, 14, 14, 0)
			rptIconFill(oP, "#4fc3f7")
			oP.drawRect(138, 166, 224, 143)
			rptIconFill(oP, "#90a4ae")
			oP.drawRoundedRect(85, 325, 330, 26, 12, 12, 0)
		case 2	# phone
			rptIconFill(oP, "#212121")
			oP.drawRoundedRect(175, 85, 150, 300, 28, 28, 0)
			rptIconFill(oP, "#29b6f6")
			oP.drawRoundedRect(187, 112, 126, 240, 12, 12, 0)
		case 3	# headphones
			rptIconPen(oP, "#37474f", 26)
			oP.setBrush(new qBrush())
			oP.drawArc(130, 110, 240, 240, 0, 180 * 16)
			oP.setPen(noPen())
			rptIconFill(oP, "#e53935")
			oP.drawRoundedRect(112, 235, 62, 112, 24, 24, 0)
			oP.drawRoundedRect(326, 235, 62, 112, 24, 24, 0)
		case 4	# watch
			rptIconFill(oP, "#455a64")
			oP.drawRoundedRect(205, 80, 90, 340, 20, 20, 0)
			rptIconFill(oP, "#263238")
			oP.drawEllipse(150, 175, 200, 200)
			rptIconFill(oP, "#eceff1")
			oP.drawEllipse(166, 191, 168, 168)
			rptIconPen(oP, "#263238", 7)
			oP.drawLine(250, 275, 250, 215)
			oP.drawLine(250, 275, 295, 290)
		case 5	# camera
			rptIconFill(oP, "#455a64")
			oP.drawRoundedRect(95, 155, 310, 200, 26, 26, 0)
			oP.drawRoundedRect(185, 125, 80, 40, 10, 10, 0)
			rptIconFill(oP, "#263238")
			oP.drawEllipse(180, 185, 140, 140)
			rptIconFill(oP, "#4fc3f7")
			oP.drawEllipse(205, 210, 90, 90)
		else	# speaker
			rptIconFill(oP, "#37474f")
			oP.drawRoundedRect(145, 85, 210, 315, 30, 30, 0)
			rptIconFill(oP, "#90a4ae")
			oP.drawEllipse(190, 125, 120, 120)
			oP.drawEllipse(215, 285, 70, 70)
			rptIconFill(oP, "#37474f")
			oP.drawEllipse(225, 160, 50, 50)
	}
	finish(aC, cFile)

func noPen
	oPen = new qPen()
	oPen.setStyle(0)
	return oPen
