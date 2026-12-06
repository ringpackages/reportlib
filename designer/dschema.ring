/*
**	Project : Ring Report Designer
**	File    : designer/dschema.ring
**	Purpose : Property schema - describes the properties shown in the property editor
**
**	Row : [ key, label, kind, options ]
**	Kinds : sec (section title)  str  expr  memo  num  bool  combo  color  font  file
*/

func rptPropSchema cType
	aRows = []
	aRows + [ "", "Position", "sec", "" ]
	aRows + [ "x", "Left (mm)", "num", "" ]
	aRows + [ "y", "Top (mm)", "num", "" ]
	aRows + [ "w", "Width (mm)", "num", "" ]
	aRows + [ "h", "Height (mm)", "num", "" ]
	aRows + [ "stretch", "Stretch to band height", "bool", "" ]
	switch cType {
		case C_EL_TEXT
			aRows + [ "", "Text", "sec", "" ]
			aRows + [ "text", "Text", "memo", "" ]
			aRows + [ "format", "Format", "combo-edit", [ "", "#,##0.00", "#,##0", "0.00", "0%", "$ #,##0.00",
					"dd/MM/yyyy", "yyyy-MM-dd", "dd MMM yyyy", "HH:mm:ss", "upper", "lower", "title" ] ]
			aRows + [ "", "Font", "sec", "" ]
			aRows + [ "fontname", "Font name", "font", "" ]
			aRows + [ "fontsize", "Size (pt)", "num", "" ]
			aRows + [ "bold", "Bold", "bool", "" ]
			aRows + [ "italic", "Italic", "bool", "" ]
			aRows + [ "underline", "Underline", "bool", "" ]
			aRows + [ "color", "Text color", "color", "" ]
			aRows + [ "", "Layout", "sec", "" ]
			aRows + [ "align", "Horizontal align", "combo", [ "left", "center", "right" ] ]
			aRows + [ "valign", "Vertical align", "combo", [ "top", "middle", "bottom" ] ]
			aRows + [ "wrap", "Word wrap", "bool", "" ]
			aRows + [ "grow", "Grow with text", "bool", "" ]
			aRows + [ "hidedup", "Hide repeated values", "bool", "" ]
			aRows + [ "padding", "Padding (mm)", "num", "" ]
			aRows + [ "", "Appearance", "sec", "" ]
			aRows + [ "fill", "Background", "color", "" ]
			aRows + [ "fill2", "Gradient end color", "color", "" ]
			aRows + [ "gradient", "Gradient direction", "combo", [ "vertical", "horizontal" ] ]
			aRows + [ "border", "Borders (LTRB)", "combo-edit", [ "", "LTRB", "B", "T", "TB", "L", "R", "LR" ] ]
			aRows + [ "bordercolor", "Border color", "color", "" ]
			aRows + [ "borderwidth", "Border width (mm)", "num", "" ]
		case C_EL_LINE
			aRows + [ "", "Line", "sec", "" ]
			aRows + [ "style", "Direction", "combo", [ "horizontal", "vertical", "diagonal", "diagonal2" ] ]
			aRows + [ "linecolor", "Color", "color", "" ]
			aRows + [ "linewidth", "Width (mm)", "num", "" ]
			aRows + [ "pen", "Style", "combo", [ "solid", "dash", "dot", "dashdot" ] ]
		case C_EL_SHAPE
			aRows + [ "", "Shape", "sec", "" ]
			aRows + [ "shape", "Shape", "combo", [ "rect", "rounded", "pill", "ellipse", "triangle", "diamond", "arrow" ] ]
			aRows + [ "fill", "Fill color", "color", "" ]
			aRows + [ "fill2", "Gradient end color", "color", "" ]
			aRows + [ "gradient", "Gradient direction", "combo", [ "vertical", "horizontal" ] ]
			aRows + [ "opacity", "Opacity (0-100)", "num", "" ]
			aRows + [ "shadow", "Shadow offset (mm)", "num", "" ]
			aRows + [ "percent", "Data bar value (0-100)", "expr", "" ]
			aRows + [ "trackcolor", "Data bar track color", "color", "" ]
			aRows + [ "bordercolor", "Border color", "color", "" ]
			aRows + [ "borderwidth", "Border width (mm)", "num", "" ]
			aRows + [ "radius", "Corner radius (mm)", "num", "" ]
		case C_EL_IMAGE
			aRows + [ "", "Image", "sec", "" ]
			aRows + [ "source", "File / expression", "file", "" ]
			aRows + [ "fit", "Fit", "combo", [ "keep", "stretch", "center", "cover" ] ]
			aRows + [ "clip", "Clip shape", "combo", [ "", "rounded", "ellipse", "pill", "diamond" ] ]
			aRows + [ "radius", "Corner radius (mm)", "num", "" ]
			aRows + [ "opacity", "Opacity (0-100)", "num", "" ]
			aRows + [ "fill", "Background", "color", "" ]
			aRows + [ "fill2", "Gradient end color", "color", "" ]
			aRows + [ "gradient", "Gradient direction", "combo", [ "vertical", "horizontal" ] ]
			aRows + [ "border", "Borders (LTRB)", "combo-edit", [ "", "LTRB", "B", "T", "TB", "L", "R", "LR" ] ]
			aRows + [ "bordercolor", "Border color", "color", "" ]
			aRows + [ "borderwidth", "Border width (mm)", "num", "" ]
		case C_EL_CHART
			aRows + [ "", "Chart", "sec", "" ]
			aRows + [ "kind", "Type", "combo", [ "bar", "hbar", "line", "area", "pie", "donut" ] ]
			aRows + [ "title", "Title", "str", "" ]
			aRows + [ "", "Data", "sec", "" ]
			aRows + [ "source", "Data set / list expr (empty = main)", "expr", "" ]
			aRows + [ "label", "Label expression", "expr", "" ]
			aRows + [ "values", "Value expressions (comma)", "expr", "" ]
			aRows + [ "seriesnames", "Series names (comma)", "str", "" ]
			aRows + [ "aggregate", "Group same labels", "combo", [ "sum", "avg", "count", "min", "max", "none" ] ]
			aRows + [ "sort", "Sort by first series", "combo", [ "none", "asc", "desc" ] ]
			aRows + [ "top", "Show only top N (0 = all)", "num", "" ]
			aRows + [ "", "Appearance", "sec", "" ]
			aRows + [ "stacked", "Stacked bars", "bool", "" ]
			aRows + [ "showvalues", "Show values", "bool", "" ]
			aRows + [ "grid", "Grid lines", "bool", "" ]
			aRows + [ "legend", "Legend", "combo", [ "auto", "bottom", "right", "none" ] ]
			aRows + [ "colors", "Colors (#rrggbb, comma)", "str", "" ]
			aRows + [ "format", "Number format", "str", "" ]
			aRows + [ "fontname", "Font name", "font", "" ]
			aRows + [ "fontsize", "Size (pt)", "num", "" ]
			aRows + [ "titlecolor", "Title color", "color", "" ]
			aRows + [ "textcolor", "Text color", "color", "" ]
			aRows + [ "fill", "Background", "color", "" ]
			aRows + [ "fill2", "Gradient end color", "color", "" ]
			aRows + [ "gradient", "Gradient direction", "combo", [ "vertical", "horizontal" ] ]
			aRows + [ "bordercolor", "Border color", "color", "" ]
			aRows + [ "borderwidth", "Border width (mm)", "num", "" ]
		case C_EL_BARCODE
			aRows + [ "", "Barcode", "sec", "" ]
			aRows + [ "data", "Data", "expr", "" ]
			aRows + [ "kind", "Type", "combo", [ "code39", "ean13", "qr" ] ]
			aRows + [ "qrlevel", "QR error correction", "combo", [ "L", "M", "Q", "H" ] ]
			aRows + [ "quiet", "QR quiet zone (modules)", "num", "" ]
			aRows + [ "fill", "Background", "color", "" ]
			aRows + [ "showtext", "Show text", "bool", "" ]
			aRows + [ "color", "Color", "color", "" ]
			aRows + [ "fontname", "Font name", "font", "" ]
			aRows + [ "fontsize", "Size (pt)", "num", "" ]
	}
	aRows + [ "", "General", "sec", "" ]
	aRows + [ "name", "Name", "str", "" ]
	aRows + [ "visible", "Visible when", "expr", "" ]
	return aRows

func rptBandSchema cBandType
	aRows = []
	aRows + [ "", "Band", "sec", "" ]
	aRows + [ "height", "Height (mm)", "num", "" ]
	aRows + [ "visible", "Print when", "expr", "" ]
	aRows + [ "newpage", "Start on a new page", "bool", "" ]
	if cBandType = C_BAND_DETAIL {
		aRows + [ "", "Master / Detail", "sec", "" ]
		aRows + [ "source", "Child data set / list", "expr", "" ]
		aRows + [ "filter", "Child filter", "expr", "" ]
	}
	return aRows

func rptReportSchema
	aRows = []
	aRows + [ "", "Report", "sec", "" ]
	aRows + [ "title", "Title", "str", "" ]
	aRows + [ "dataset", "Main data set", "expr", "" ]
	aRows + [ "filter", "Filter", "expr", "" ]
	aRows + [ "sort", "Sort by", "str", "" ]
	aRows + [ "", "Page", "sec", "" ]
	aRows + [ "p.size", "Paper size", "combo", rptPaperNames() ]
	aRows + [ "p.orientation", "Orientation", "combo", [ "portrait", "landscape" ] ]
	aRows + [ "p.width", "Width (mm)", "num", "" ]
	aRows + [ "p.height", "Height (mm)", "num", "" ]
	aRows + [ "p.ml", "Left margin (mm)", "num", "" ]
	aRows + [ "p.mt", "Top margin (mm)", "num", "" ]
	aRows + [ "p.mr", "Right margin (mm)", "num", "" ]
	aRows + [ "p.mb", "Bottom margin (mm)", "num", "" ]
	return aRows

func rptPaperNames
	aNames = []
	for aPaper in C_RPT_PAPERS { aNames + aPaper[1] }
	return aNames
