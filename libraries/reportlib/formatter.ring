/*
**	Project : Ring Report Designer
**	File    : libraries/reportlib/formatter.ring
**	Purpose : Number / Date formatting (format strings used by report elements)
**
**	Number patterns   : "#,##0.00"  "0.0"  "0000"  "$ #,##0"  "0.#%"  "#,##0.00 USD"
**	Date patterns     : "dd/MM/yyyy"  "yyyy-MM-dd HH:mm:ss"  "dddd, d MMMM yyyy"  "MMM yy"
**	Other             : "upper" "lower" "title" are text conversions
*/

$aRptMonthNames = [ "January","February","March","April","May","June","July",
		    "August","September","October","November","December" ]
$aRptDayNames   = [ "Sunday","Monday","Tuesday","Wednesday","Thursday","Friday","Saturday" ]

# Arabic names (monthname(n,"ar") and dayname(d,"ar"))
$aRptMonthNamesAr = [ "يناير","فبراير","مارس","أبريل","مايو","يونيو","يوليو",
		      "أغسطس","سبتمبر","أكتوبر","نوفمبر","ديسمبر" ]
$aRptDayNamesAr   = [ "الأحد","الاثنين","الثلاثاء","الأربعاء","الخميس","الجمعة","السبت" ]

func rptFormat value, cFormat
	# Main entry : format a value using a format string
	if cFormat = "" { return rptStr(value) }
	cLower = lower(cFormat)
	switch cLower {
		case "upper"	return upper(rptStr(value))
		case "lower"	return lower(rptStr(value))
		case "title"	return rptTitleCase(rptStr(value))
	}
	if rptIsDateFormat(cFormat) {
		aDate = rptParseDate(value)
		if len(aDate) = 0 { return rptStr(value) }
		return rptFormatDate(aDate, cFormat)
	}
	if rptIsNumberLike(value) or isnumber(value) {
		return rptFormatNumber(rptNum(value), cFormat)
	}
	return rptStr(value)

func rptTitleCase cText
	cOut = ""
	lStart = true
	nLenText = len(cText)
	for i = 1 to nLenText {
		c = cText[i]
		if lStart { cOut += upper(c) else cOut += lower(c) }
		lStart = (c = " " or c = "-" or c = "_")
	}
	return cOut

# Numbers
#-----------------------------------------------------------------------------

func rptFormatNumber nValue, cFormat
	nLen = len(cFormat)
	nFirst = 0
	nLast = 0
	for i = 1 to nLen {
		c = cFormat[i]
		if c = "#" or c = "0" or c = "," or c = "." {
			if nFirst = 0 { nFirst = i }
			nLast = i
		}
	}
	if nFirst = 0 { return cFormat }
	cPrefix = left(cFormat, nFirst - 1)
	cSuffix = substr(cFormat, nLast + 1)
	cPattern = substr(cFormat, nFirst, nLast - nFirst + 1)
	if substr(cPrefix + cSuffix, "%") > 0 { nValue *= 100 }

	# Analyse the pattern
	nDot = substr(cPattern, ".")
	lThousands = false
	nMinInt = 0
	nMinFrac = 0
	nMaxFrac = 0
	nLenPattern = len(cPattern)
	for i = 1 to nLenPattern {
		c = cPattern[i]
		if nDot = 0 or i < nDot {
			if c = "," {
				lThousands = true
			but c = "0"
				nMinInt++
			}
		else
			if c = "0" {
				nMinFrac++ nMaxFrac++
			but c = "#"
				nMaxFrac++
			}
		}
	}

	lNegative = nValue < 0
	nAbs = fabs(nValue)
	nScaled = floor( nAbs * pow(10, nMaxFrac) + 0.5 )
	cDigits = rptPadLeft( "" + nScaled, nMaxFrac + 1, "0" )
	cInt  = left(cDigits, len(cDigits) - nMaxFrac)
	cFrac = right(cDigits, nMaxFrac)
	if nMaxFrac = 0 { cFrac = "" }

	# Remove optional fraction digits ('#') that are zeros
	nFracLen = len(cFrac)
	while nFracLen > nMinFrac and right(cFrac,1) = "0" {
		nFracLen--
		cFrac = left(cFrac, nFracLen)
	}
	cInt = rptPadLeft(cInt, nMinInt, "0")
	if nMinInt = 0 and cInt = "0" and cFrac != "" { cInt = "" }
	if lThousands { cInt = rptGroupThousands(cInt) }
	cOut = cInt
	if cFrac != "" { cOut += "." + cFrac }
	if lNegative and nScaled != 0 { cOut = "-" + cOut }
	return cPrefix + cOut + cSuffix

func rptGroupThousands cInt
	nLen = len(cInt)
	if nLen <= 3 { return cInt }
	cOut = ""
	nCount = 0
	for i = nLen to 1 step -1 {
		if nCount > 0 and nCount % 3 = 0 { cOut = "," + cOut }
		cOut = cInt[i] + cOut
		nCount++
	}
	return cOut

# Dates
#-----------------------------------------------------------------------------

func rptIsDateFormat cFormat
	if substr(cFormat,"#") > 0 or substr(cFormat,"0") > 0 { return false }
	return substr(cFormat,"yy") > 0 or substr(cFormat,"dd") > 0 or
	       substr(cFormat,"MM") > 0 or substr(cFormat,"HH") > 0 or
	       substr(cFormat,"hh") > 0 or substr(cFormat,"mm") > 0 or
	       substr(cFormat,"ss") > 0

func rptParseDate value
	# Returns [ year, month, day, hour, minute, second ] or [] when not a date
	# Supported : "dd/mm/yyyy"  "yyyy-mm-dd"  with optional " hh:mm:ss" or "Thh:mm:ss"
	if not isstring(value) { return [] }
	cText = trim(value)
	if len(cText) < 5 { return [] }
	cDate = cText
	cTime = ""
	nPos = substr(cText, " ")
	if nPos = 0 { nPos = substr(cText, "T") }
	if nPos > 0 {
		cDate = left(cText, nPos - 1)
		cTime = trim(substr(cText, nPos + 1))
	}
	aOut = []
	if substr(cDate, "/") > 0 {
		aParts = rptSplit(cDate, "/")
		if len(aParts) != 3 { return [] }
		aOut = [ aParts[3], aParts[2], aParts[1] ]
	elseif substr(cDate, "-") > 0
		aParts = rptSplit(cDate, "-")
		if len(aParts) != 3 { return [] }
		aOut = aParts
	elseif substr(cDate, ":") > 0 and nPos = 0
		# Time only
		aOut = [ "1970", "1", "1" ]
		cTime = cDate
	else
		return []
	}
	for i = 1 to 3 {
		if not rptIsNumeric(aOut[i]) { return [] }
		aOut[i] = number(aOut[i])
	}
	aTime = [0,0,0]
	if cTime != "" {
		aT = rptSplit(cTime, ":")
		nLenT = len(aT)
		for i = 1 to rptMin(nLenT,3) {
			if rptIsNumeric(aT[i]) { aTime[i] = number(aT[i]) }
		}
	}
	return [ aOut[1], aOut[2], aOut[3], aTime[1], aTime[2], aTime[3] ]

func rptDaysFromCivil y, m, d
	# Days since 1970-01-01 (proleptic Gregorian calendar)
	if m <= 2 { y-- }
	nEra = floor(y / 400)
	nYoe = y - nEra * 400
	if m > 2 { nMp = m - 3 else nMp = m + 9 }
	nDoy = floor( (153 * nMp + 2) / 5 ) + d - 1
	nDoe = nYoe * 365 + floor(nYoe / 4) - floor(nYoe / 100) + nDoy
	return nEra * 146097 + nDoe - 719468

func rptCivilFromDays nDays
	# Returns [ y, m, d ]
	nDays += 719468
	nEra = floor(nDays / 146097)
	nDoe = nDays - nEra * 146097
	nYoe = floor( (nDoe - floor(nDoe/1460) + floor(nDoe/36524) - floor(nDoe/146096)) / 365 )
	y = nYoe + nEra * 400
	nDoy = nDoe - (365 * nYoe + floor(nYoe/4) - floor(nYoe/100))
	nMp = floor( (5 * nDoy + 2) / 153 )
	d = nDoy - floor( (153 * nMp + 2) / 5 ) + 1
	if nMp < 10 { m = nMp + 3 else m = nMp - 9 }
	if m <= 2 { y++ }
	return [ y, m, d ]

func rptDayOfWeek y, m, d
	# 1 = Sunday ... 7 = Saturday
	nDays = rptDaysFromCivil(y, m, d)
	return ( (nDays + 4) % 7 + 7 ) % 7 + 1

func rptAddDays value, nDays
	aDate = rptParseDate(value)
	if len(aDate) = 0 { return value }
	aNew = rptCivilFromDays( rptDaysFromCivil(aDate[1],aDate[2],aDate[3]) + nDays )
	return rptPadLeft(""+aNew[3],2,"0") + "/" + rptPadLeft(""+aNew[2],2,"0") + "/" + aNew[1]

func rptFormatDate aDate, cFormat
	y = aDate[1]  m = aDate[2]  d = aDate[3]
	h = aDate[4]  n = aDate[5]  s = aDate[6]
	nWeekDay = rptDayOfWeek(y, m, d)
	cOut = ""
	nLen = len(cFormat)
	i = 1
	while i <= nLen {
		c = cFormat[i]
		nRun = 1
		while i + nRun <= nLen and cFormat[i + nRun] = c { nRun++ }
		cPart = ""
		switch c {
			case "y"
				if nRun <= 2 { cPart = right(""+y, 2) else cPart = rptPadLeft(""+y, 4, "0") }
			case "M"
				switch nRun {
					case 1	cPart = "" + m
					case 2	cPart = rptPadLeft(""+m, 2, "0")
					case 3	cPart = left($aRptMonthNames[m], 3)
					else	cPart = $aRptMonthNames[m]
				}
			case "d"
				switch nRun {
					case 1	cPart = "" + d
					case 2	cPart = rptPadLeft(""+d, 2, "0")
					case 3	cPart = left($aRptDayNames[nWeekDay], 3)
					else	cPart = $aRptDayNames[nWeekDay]
				}
			case "H"
				cPart = rptPadLeft(""+h, nRun, "0")
			case "h"
				nH = h % 12
				if nH = 0 { nH = 12 }
				cPart = rptPadLeft(""+nH, nRun, "0")
			case "m"
				cPart = rptPadLeft(""+n, nRun, "0")
			case "s"
				cPart = rptPadLeft(""+s, nRun, "0")
			case "t"
				if h < 12 { cPart = "AM" else cPart = "PM" }
			else
				cPart = rptRepeat(c, nRun)
		}
		cOut += cPart
		i += nRun
	}
	return cOut

func rptToday
	return rptParseDate(date())

func rptNow
	aDate = rptParseDate(date())
	aTime = rptSplit(time(), ":")
	if len(aDate) = 0 { return [] }
	aDate[4] = number(aTime[1])
	aDate[5] = number(aTime[2])
	aDate[6] = number(aTime[3])
	return aDate
