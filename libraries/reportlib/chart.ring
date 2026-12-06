/*
**	Project : Ring Report Designer
**	File    : libraries/reportlib/chart.ring
**	Purpose : Chart helpers (functions) - axis scales, palettes, expression lists
*/

$aRptChartPalette = [ "#4facfe", "#f7971e", "#38ef7d", "#ee0979", "#a18cd1",
		      "#ffd200", "#00c6ff", "#ff6a00", "#11998e", "#614385" ]

func rptChartPalette
	return $aRptChartPalette

# Split "a, f(b, c), 'x,y'" at top level commas
func rptSplitTop cText, cSeparator
	aOut = []
	cCurrent = ""
	nDepth = 0
	cQuote = ""
	nLenText = len(cText)
	for i = 1 to nLenText {
		c = cText[i]
		if cQuote != "" {
			cCurrent += c
			if c = cQuote { cQuote = "" }
			loop
		}
		if c = '"' or c = "'" {
			cQuote = c
			cCurrent += c
			loop
		}
		if c = "(" or c = "[" { nDepth++ }
		if c = ")" or c = "]" { nDepth-- }
		if c = cSeparator and nDepth = 0 {
			aOut + trim(cCurrent)
			cCurrent = ""
		else
			cCurrent += c
		}
	}
	if trim(cCurrent) != "" or len(aOut) > 0 { aOut + trim(cCurrent) }
	return aOut

# A "nice" axis : returns [ start, step, count ]
func rptNiceTicks nMin, nMax, nTarget
	if nMax <= nMin { nMax = nMin + 1 }
	nRough = (nMax - nMin) / nTarget
	nMagnitude = pow(10, floor(log(nRough) / log(10)))
	nNorm = nRough / nMagnitude
	if nNorm <= 1 {
		nStep = 1
	elseif nNorm <= 2
		nStep = 2
	elseif nNorm <= 2.5
		nStep = 2.5
	elseif nNorm <= 5
		nStep = 5
	else
		nStep = 10
	}
	nStep = nStep * nMagnitude
	nStart = floor(nMin / nStep) * nStep
	nEnd = ceil(nMax / nStep) * nStep
	nCount = floor((nEnd - nStart) / nStep + 0.5)
	if nCount < 1 { nCount = 1 }
	return [ nStart, nStep, nCount ]

# Mix two #RRGGBB colors (nT = 0..1)
func rptMixColor cColor1, cColor2, nT
	aA = rptColorToRGB(cColor1)
	aB = rptColorToRGB(cColor2)
	return rptRGBToColor( floor(aA[1] + (aB[1] - aA[1]) * nT),
			      floor(aA[2] + (aB[2] - aA[2]) * nT),
			      floor(aA[3] + (aB[3] - aA[3]) * nT) )
