/*
**	Project : Ring Report Designer
**	File    : libraries/reportlib/constants.ring
**	Purpose : Constants shared by the report engine and the designer
*/

# Library information
	C_RPT_VERSION	= "1.0"
	C_RPT_FILEEXT	= ".rrpt"			# Report template file extension
	C_RPT_FORMAT	= 1				# Template file format version

# Band types (the order of this list is the order of printing/design)
	C_BAND_REPORTHEADER	= "reportheader"	# Printed once, first page
	C_BAND_PAGEHEADER	= "pageheader"		# Printed on top of every page
	C_BAND_COLUMNHEADER	= "columnheader"	# Printed after the page header, before the data
	C_BAND_GROUPHEADER	= "groupheader"		# Printed when a group starts
	C_BAND_DETAIL		= "detail"		# Printed for every record
	C_BAND_GROUPFOOTER	= "groupfooter"		# Printed when a group ends
	C_BAND_REPORTFOOTER	= "reportfooter"	# Printed once, after the last record
	C_BAND_PAGEFOOTER	= "pagefooter"		# Printed at the bottom of every page

# Element types
	C_EL_TEXT	= "text"
	C_EL_LINE	= "line"
	C_EL_SHAPE	= "shape"
	C_EL_IMAGE	= "image"
	C_EL_BARCODE	= "barcode"
	C_EL_CHART	= "chart"
	C_EL_CROSSTAB	= "crosstab"
	C_EL_SUBREPORT	= "subreport"

# Aggregate scopes
	C_SCOPE_REPORT	= 1
	C_SCOPE_PAGE	= 2
	C_SCOPE_GROUP	= 3

# Millimeters -> Layout units (1/10 mm). Layout units are integers so we can use
# the integer based QPainter API of RingQt without losing precision
	C_RPT_UNIT	= 10

# Points -> layout units (1 pt = 25.4/72 mm)
	C_RPT_PT2UNIT	= 3.5277778

# Default font used by new report elements
	C_RPT_DEFAULTFONT	= "Arial"
	C_RPT_DEFAULTSIZE	= 10

# Paper sizes (mm) : [ name, width, height ]
	C_RPT_PAPERS = [
		[ "A3"     , [ 297 , 420 ] ],
		[ "A4"     , [ 210 , 297 ] ],
		[ "A5"     , [ 148 , 210 ] ],
		[ "A6"     , [ 105 , 148 ] ],
		[ "B4"     , [ 250 , 353 ] ],
		[ "B5"     , [ 176 , 250 ] ],
		[ "Letter" , [ 215.9 , 279.4 ] ],
		[ "Legal"  , [ 215.9 , 355.6 ] ],
		[ "Custom" , [ 210 , 297 ] ]
	]

# Qt constants missing from RingQt
	C_QT_ALIGNCENTER	= 0x84
	C_QT_STRONGFOCUS	= 11
	C_QT_TEXTUNDERICON	= 3
	C_QT_TEXTBESIDEICON	= 2
	C_QT_ICONONLY		= 0
	C_QT_SHIFT		= 0x02000000
	C_QT_CTRL		= 0x04000000
	C_QT_ALT		= 0x08000000

# Cache used by the designer (installed font families)
$aRptFontFamilies = []

# Last error message (see rptLastError())
$cRptLastError = ""
