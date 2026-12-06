/*
**	Project : Ring Report Designer
**	File    : designer/dutils.ring
**	Purpose : Helper functions used by the designer UI
*/

func rptPen cColor, nWidth, nStyle
	oPen = new qPen()
	oPen.setColor(rptQColor(cColor))
	oPen.setWidth(nWidth)
	oPen.setStyle(nStyle)
	return oPen

func rptBrush cColor
	oBrush = new qBrush()
	oBrush.setStyle(1)
	oBrush.setColor(rptQColor(cColor))
	return oBrush

func rptBrushAlpha cColor, nAlpha
	oBrush = new qBrush()
	oBrush.setStyle(1)
	oBrush.setColor(rptQColorAlpha(cColor, nAlpha))
	return oBrush

func rptPickColor cInitial
	# Show the color dialog, returns "#RRGGBB" or the initial color when cancelled
	oDialog = new qColorDialog()
	if cInitial != "" { oDialog.setCurrentColor(rptQColor(cInitial)) }
	if oDialog.exec() = 1 {
		oColor = oDialog.selectedColor()
		return rptRGBToColor(oColor.red(), oColor.green(), oColor.blue())
	}
	return cInitial

func rptFontFamilies
	# Installed font families as a Ring list (cached)
	if len($aRptFontFamilies) = 0 {
		oDatabase = new qFontDatabase()
		oFamilies = oDatabase.families(0)
		for i = 0 to oFamilies.count() - 1 { $aRptFontFamilies + oFamilies.at(i) }
		if len($aRptFontFamilies) = 0 {
			$aRptFontFamilies = [ "Arial", "Times New Roman", "Courier New", "Tahoma", "Verdana" ]
		}
	}
	return $aRptFontFamilies

func rptSplitCSV cText
	# "a, b, c" -> [ "a", "b", "c" ]
	aOut = []
	for cItem in rptSplit(cText, ",") {
		cItem = trim(cItem)
		if cItem != "" { aOut + cItem }
	}
	return aOut

func rptJoin aList, cSep
	cOut = ""
	nLenList = len(aList)
	for i = 1 to nLenList {
		if i > 1 { cOut += cSep }
		cOut += rptStr(aList[i])
	}
	return cOut

# A Ring list of strings as a QStringList (needed by qTreeWidget.setHeaderLabels)
func rptStringList aItems
	oList = new qStringList()
	for cItem in aItems { oList.append(cItem) }
	return oList
