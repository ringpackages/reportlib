# ringbc.ring - Barcode generator in pure Ring: EAN-13 and CODE128 (sets A, B and C).
#
# USAGE
#   aresult = bc_generate(ctext, ctype, ncellsize, nheight, nquietzone, awant)
#     ctext       text to encode; escape sequences are expanded (see bc_unescape)
#     ctype       "EAN13" | "CODE128A" | "CODE128B" | "CODE128C"
#                 "AUTO"     pick any barcode type that carries the text
#                 "CODE128"  pick among the CODE128 sets only
#                 left out   use $bctype
#     ncellsize   width of one module - the thinnest bar - in pixels
#     nheight     height of the symbol, in pixels
#     nquietzone  blank margin on each side, in pixels
#     awant       parts to build: "svg", "ascii", "matrix", "stats", "info"
#   Pass null for any argument to take its global default. If the barcode type named cannot
#   carry the text, the nearest one that can is used instead and a warning is recorded.
#
# RESULT, one key per part asked for:
#   :svg      the symbol as a complete <svg> element
#   :ascii    the symbol drawn with block characters
#   :matrix   one line of "0 " and "1 " module values, quiet zone included
#   :stats    the same numbers as a report to read
#   :info     [:type] the barcode type used, [:text] the text actually encoded with its
#             check digit, [:checksum], [:modules] the width in modules, [:warnings]
#
# The library prints nothing and writes no file. Warnings go to [:info][:warnings], and the
# caller decides whether to show them. Only the command-line block below writes to disk.
#
# Optional arguments are tested with isnull(), not with '= null': in Ring null is the empty
# string and 0 = "" is true, so '= null' would read a quiet zone of zero as "not given".
#
# GLOBALS holding the defaults: $bctext, $bctype, $bccellsize, $bcheight, $bcquietzone,
# $bcstats. $code128table, $ean13l, $ean13g, $ean13r and $ean13parity hold the tables of the
# two standards. Requires stdlibcore.ring.
Load "stdlibcore.ring"
$bctext = "Hello World!"
$bctype = "EAN13"
$bccellsize = 2
$bcheight = 300
$bcquietzone = 20
$bcstats = 1
$bcwarnings = []
$code128table = [
	"212222", "222122", "222221", "121223", "121322", "131222", "122213", "122312", "132212", "221213", 
	"221312", "231212", "112232", "122132", "122231", "113222", "123122", "123221", "223211", "221132", 
	"221231", "213212", "223112", "312131", "311222", "321122", "321221", "312212", "322112", "322211", 
	"212123", "212321", "232121", "111323", "131123", "131321", "112313", "132113", "132311", "211313", 
	"231113", "231311", "112133", "112331", "132131", "113123", "113321", "133121", "313121", "211331", 
	"231131", "213113", "213311", "213131", "311123", "311321", "331121", "312113", "312311", "332111", 
	"314111", "221411", "431111", "111224", "111422", "121124", "121421", "141122", "141221", "112214", 
	"112412", "122114", "122411", "142112", "142211", "241211", "221114", "413111", "241112", "134111", 
	"111242", "121142", "121241", "114212", "124112", "124211", "411212", "421112", "421211", "212141", 
	"214121", "412121", "111143", "111341", "131141", "114113", "114311", "411113", "411311", "113141", 
	"114131", "311141", "411131", "211412", "211214", "211232", "2331112"
]
$ean13l = ["0001101", "0011001", "0010011", "0111101", "0100011", "0110001", "0101111", "0111011", "0110111", "0001011"]
$ean13g = ["0100111", "0110011", "0011011", "0100001", "0011101", "0111001", "0000101", "0010001", "0001001", "0010111"]
$ean13r = ["1110010", "1100110", "1101100", "1000010", "1011100", "1001110", "1010000", "1000100", "1001000", "1110100"]
$ean13parity = ["LLLLLL", "LLGLGG", "LLGGLG", "LLGGGL", "LGLLGG", "LGGLLG", "LGGGLL", "LGLGLG", "LGLGGL", "LGGLGL"]
$bcmodules = []
$bcflat = ""
$bcwidth = 0
$bctypeused = ""
$bctextclean = ""
$bcchecksum = 0
# Run this file directly and it works as a small tool, so the library can be tried without
# writing a program:  ring ringbc.ring "590123412345" EAN13 2 300 20
# With no arguments it prints the current defaults and uses them. It writes bc_image.svg,
# bc_ascii.txt, bc_matrix.txt and, when $bcstats is on, bc_stats.txt into the current folder.
If ismainsourcefile()
	aarguments = apparguments()
	nargumentcount = len(aarguments)
	If nargumentcount = 0
		? "" ? "--- BARCODE GENERATOR: Tutorial & Usage ---"
		? 'Usage: ring ringbc.ring ["text"] [type] [width] [height] [margin]'
		? 'Example: ring ringbc.ring "Hello World!" EAN13 2 300 20'
		? "" ? " - Note: 'EAN13' is the default to show auto-fallback if text is non-numeric."
		? "" ? "Applying current default settings:"
		? " - Text: "+'"'+$bctext+'"'
		? " - Type: "+$bctype+" (AUTO | EAN13 | CODE128A | CODE128B | CODE128C)"
		? "   AUTO lets this library pick the barcode type that carries the text whole."
		? " - Cell Width: "+$bccellsize+" (px)"
		? " - Height: "+$bcheight+" (px)"
		? " - Quiet Zone (margin): "+$bcquietzone+" (px)"
		? "---------------------------------------"
	Else 
		If nargumentcount >= 1 $bctext = aarguments[1] Ok 
		If nargumentcount >= 2 $bctype = aarguments[2] Ok 
		If nargumentcount >= 3 $bccellsize = number(aarguments[3]) Ok 
		If nargumentcount >= 4 $bcheight = number(aarguments[4]) Ok 
		If nargumentcount >= 5 $bcquietzone = number(aarguments[5]) Ok 
	Ok 
	awantedparts = ["svg", "ascii", "matrix", "info"]
	If $bcstats add(awantedparts, "stats") Ok 
	aoutput = bc_generate($bctext, $bctype, $bccellsize, $bcheight, $bcquietzone, awantedparts)
	For cwarning In aoutput[:info][:warnings] ? cwarning Next 
	write("bc_image.svg", aoutput[:svg])
	write("bc_ascii.txt", aoutput[:ascii])
	write("bc_matrix.txt", aoutput[:matrix])
	If $bcstats write("bc_stats.txt", aoutput[:stats]) Ok 
	? "Barcode generation complete."
	? "Files created:"
	? " - bc_image.svg"
	? " - bc_ascii.txt"
	? " - bc_matrix.txt"
	If $bcstats ? " - bc_stats.txt" Ok 
Ok 

# Prepares the state for one symbol: expands the escapes, clears the modules and warnings of
# the previous call, settles the barcode type and checks the text against it. Both paths are
# checked here, the type named by the caller and the one chosen automatically.
Func bc_init(ctext, ctype)

	$bcwarnings = []

	ctext = bc_unescape(ctext)
	$bctextclean = ctext 
	$bcmodules = []
	$bcflat = ""
	$bcwidth = 0
	$bcchecksum = 0
	If upper(ctype) = "AUTO"
		cchosentype = bc_smartdetect(ctext, null)
	Elseif isnull(ctype) Or upper(ctype) = "CODE128"
		cchosentype = bc_smartdetect(ctext, ctype)
	Else 
		cchosentype = upper(ctype)
	Ok 
	$bctypeused = bc_validateandfix(ctext, cchosentype)
	
# Expands \n \r \t \0 \a \b \f \v \e \\ and \xNN in the text. Ring strings have no escape
# sequences of their own - "\n" in Ring source is a backslash followed by a letter - so this
# is the only way a caller can put a control character into a barcode. Any other backslash
# is kept as it is.
Func bc_unescape(ctext)

	cresult = ""
	npos = 1
	nlength = len(ctext)
	While npos <= nlength 
		cchar = substr(ctext, npos, 1)
		If cchar != "\"
			cresult += cchar 
			npos++
		Else 
			If npos = nlength 
				cresult += cchar 
				npos++
			Else 
				cescapechar = substr(ctext, npos+1, 1)
				If cescapechar = "n" cresult += char(10)
					npos += 2
				Elseif cescapechar = "r" cresult += char(13)
					npos += 2
				Elseif cescapechar = "t" cresult += char(9)
					npos += 2
				Elseif cescapechar = "0" cresult += char(0)
					npos += 2
				Elseif cescapechar = "a" cresult += char(7)
					npos += 2
				Elseif cescapechar = "b" cresult += char(8)
					npos += 2
				Elseif cescapechar = "f" cresult += char(12)
					npos += 2
				Elseif cescapechar = "v" cresult += char(11)
					npos += 2
				Elseif cescapechar = "e" cresult += char(27)
					npos += 2
				Elseif cescapechar = "\" cresult += "\"
					npos += 2
				Elseif cescapechar = "x"
					If npos+3 <= nlength 
						chexpair = upper(substr(ctext, npos+2, 2))
						If isxdigit(substr(chexpair, 1, 1)) And isxdigit(substr(chexpair, 2, 1))
							cresult += char(dec(chexpair))
							npos += 4
						Else 
							cresult += cchar 
							npos++
						Ok 
					Else 
						cresult += cchar 
						npos++
					Ok 
				Else 
					cresult += cchar 
					npos++
				Ok 
			Ok 
		Ok 
	End 
	Return cresult 
	
# Chooses a barcode type that carries the whole text without dropping characters: EAN-13 only
# for text made of digits alone, and set A only when every character fits set A (it covers the
# control characters but not lower case). With chint given, the choice is limited to CODE128.
Func bc_smartdetect(ctext, chint)

	If isnull(chint) 
		cdigits = bc_filterdigits(ctext)
		If len(cdigits) = len(ctext) And (len(cdigits) = 12 Or len(cdigits) = 13)
			Return "EAN13"
		Ok 
	Ok 
	If bc_isvalidsetc(ctext)
		Return "CODE128C"
	Ok 
	If bc_hascontrolchars(ctext) And bc_isvalidseta(ctext)
		Return "CODE128A"
	Ok 
	Return "CODE128B"
	
# Checks the text against the barcode type it was told to use and returns the type that will
# really be used, the same one or a fallback. Fallbacks and dropped characters are recorded
# in the warnings.
Func bc_validateandfix(ctext, ctype)

	If ctype = "EAN13"
		cdigits = bc_filterdigits(ctext)
		If len(cdigits) != 12 And len(cdigits) != 13
			add($bcwarnings, "Warning: EAN13 requires 12-13 digits (found: "+len(cdigits)+"). Automatic fallback.")
			Return bc_smartdetect(ctext, "CODE128")
		Ok 
		Return "EAN13"
	Ok 
	If ctype = "CODE128C"
		If Not bc_isvalidsetc(ctext)
			If len(ctext)%2 != 0
				add($bcwarnings, "Warning: CODE128C requires even length ("+len(ctext)+" characters). Automatic fallback.")
			Else 
				add($bcwarnings, "Warning: CODE128C requires only digits 0-9. Automatic fallback.")
			Ok 
			Return bc_smartdetect(ctext, "CODE128")
		Ok 
		Return "CODE128C"
	Ok 
	If ctype = "CODE128A"
		If Not bc_isvalidseta(ctext)
			For npos = 1 To len(ctext)
				nasciicode = ascii(substr(ctext, npos, 1))
				If nasciicode > 95
					add($bcwarnings, "Warning: CODE128A does not support character '"+substr(ctext, npos, 1)+
					"' (ASCII "+nasciicode+") at position "+npos+". Fallback to CODE128B.")
					Exit 
				Ok 
			Next 
			Return "CODE128B"
		Ok 
		Return "CODE128A"
	Ok 
	If ctype = "CODE128B"
		bwarned = false 
		For npos = 1 To len(ctext)
			nasciicode = ascii(substr(ctext, npos, 1))
			If nasciicode < 32 Or nasciicode > 126
				add($bcwarnings, "Warning: CODE128B ignores ASCII character "+nasciicode+" at position "+npos+".")
				bwarned = true 
			Ok 
		Next 
		If bwarned 
			add($bcwarnings, "         Hint: use CODE128A for control characters (ASCII 0-31).")
		Ok 
		Return "CODE128B"
	Ok 
	add($bcwarnings, "Warning: type '"+ctype+"' not recognized. Fallback to CODE128B.")
	Return "CODE128B"
	
# True if the text contains at least one control character; only set A can encode them.
Func bc_hascontrolchars(ctext)

	For npos = 1 To len(ctext)
		If iscntrl(substr(ctext, npos, 1)) Return true Ok 
	Next 
	Return false 
	
# True if every character fits CODE128 set A, which covers ASCII 0 to 95: the control
# characters and upper case, but no lower case.
Func bc_isvalidseta(ctext)

	For npos = 1 To len(ctext)
		If ascii(substr(ctext, npos, 1)) > 95 Return false Ok 
	Next 
	Return true 
	
# True if the text fits CODE128 set C, which packs digits in pairs: an even number of
# characters, all of them digits.
Func bc_isvalidsetc(ctext)

	If len(ctext)%2 != 0 Return false Ok 
	For npos = 1 To len(ctext)
		If Not isdigit(substr(ctext, npos, 1)) Return false Ok 
	Next 
	Return true 
	
# Returns the digits of the text, in order, with everything else dropped.
Func bc_filterdigits(ctext)

	cdigits = ""
	For npos = 1 To len(ctext)
		cchar = substr(ctext, npos, 1)
		If isdigit(cchar) cdigits += cchar Ok 
	Next 
	Return cdigits 
	
# Turns the prepared text into the modules - the run of bars and spaces, as a string of "0"
# and "1" - and records how many there are, which is the width of the symbol in modules.
Func bc_genmodules()

	$bcmodules = []
	If $bctypeused = "EAN13"
		bc_encodeean13($bctextclean)
	Else 
		bc_encodecode128($bctextclean, $bctypeused)
	Ok 
	$bcflat = ""
	For nindex = 1 To len($bcmodules) $bcflat += $bcmodules[nindex] Next 
	$bcwidth = len($bcflat)
	
# Lays out an EAN-13 symbol: left guard, six digits, centre pattern, six digits, right guard.
# The first digit is not drawn; it is carried by the parity of the six left ones, which is how
# thirteen digits fit into twelve positions. Text shorter than twelve digits is padded with
# leading zeros, longer text is cut, and empty text falls back to a sample code.
Func bc_encodeean13(ctext)

	ctext = bc_filterdigits(ctext)
	ndigitcount = len(ctext)
	If ndigitcount = 0 ctext = "590123412345"
	Elseif ndigitcount < 12 ctext = copy("0", 12-ndigitcount)+ctext 
	Elseif ndigitcount > 12 ctext = substr(ctext, 1, 12)
	Ok 
	$bctextclean = ctext 
	$bcchecksum = bc_ean13checksum(ctext)
	cfulldigits = ctext+number($bcchecksum)
	$bctextclean = cfulldigits 
	cparitypattern = $ean13parity[number(substr(cfulldigits, 1, 1))+1]
	add($bcmodules, "101")
	For npos = 1 To 6
		ndigit = number(substr(cfulldigits, npos+1, 1))
		If substr(cparitypattern, npos, 1) = "L"
			add($bcmodules, $ean13l[ndigit+1])
		Else 
			add($bcmodules, $ean13g[ndigit+1])
		Ok 
	Next 
	add($bcmodules, "01010")
	For npos = 7 To 12
		add($bcmodules, $ean13r[number(substr(cfulldigits, npos+1, 1))+1])
	Next 
	add($bcmodules, "101")
	
# The EAN-13 check digit: the twelve digits are weighted 1 and 3 by position, and the check
# digit is the one that completes the sum to the next multiple of ten.
Func bc_ean13checksum(cdigits)

	nweightedsum = 0
	For npos = 1 To 12
		ndigit = number(substr(cdigits, npos, 1))
		If npos%2 = 0 nweightedsum += ndigit*3 Else nweightedsum += ndigit Ok 
	Next 
	Return (10-(nweightedsum%10))%10
	
# Encodes the text in CODE128: a start code naming the set, one value per character - per pair
# of digits in set C - then the check character and the stop pattern. The check is a sum
# weighted by position, modulo 103. Each value becomes modules through the standard's table.
Func bc_encodecode128(ctext, ctype)

	If len(ctext) = 0 Return Ok 
	acodevalues = []
	nstartcode = 104
	If ctype = "CODE128A" nstartcode = 103
	Elseif ctype = "CODE128C" nstartcode = 105
	Ok 
	add(acodevalues, nstartcode)
	npos = 1
	While npos <= len(ctext)
		If ctype = "CODE128C"
			nhighdigit = ascii(substr(ctext, npos, 1))-48
			nlowdigit = ascii(substr(ctext, npos+1, 1))-48
			add(acodevalues, nhighdigit*10+nlowdigit)
			npos += 2
		Else 
			nasciicode = ascii(substr(ctext, npos, 1))
			If ctype = "CODE128A"
				If nasciicode >= 32 And nasciicode <= 95 add(acodevalues, nasciicode-32)
				Elseif nasciicode >= 0 And nasciicode <= 31 add(acodevalues, nasciicode+64)
				Ok 
			Else 
				If nasciicode >= 32 And nasciicode <= 126 add(acodevalues, nasciicode-32) Ok 
			Ok 
			npos++
		Ok 
	End 
	nweightedsum = acodevalues[1]
	For nindex = 2 To len(acodevalues) nweightedsum += acodevalues[nindex]*(nindex-1) Next 
	$bcchecksum = nweightedsum%103
	add(acodevalues, $bcchecksum)
	add(acodevalues, 106)
	For ncodevalue In acodevalues 
		add($bcmodules, bc_expandpattern($code128table[ncodevalue+1]))
	Next 
	
# Each row of $code128table is a list of run lengths, not a bar pattern: every digit says how
# many modules the next run lasts, and the runs alternate bar and space starting with a bar.
# This turns one row into the modules it describes.
Func bc_expandpattern(cpattern)

	cmodules = ""
	bisbar = true 
	For npos = 1 To len(cpattern)
		cmodulebit = "0"
		If bisbar cmodulebit = "1" Ok 
		cmodules += copy(cmodulebit, number(substr(cpattern, npos, 1)))
		bisbar = Not bisbar 
	Next 
	Return cmodules 
	
# Draws the symbol as an SVG element: white background, one black rectangle per bar, full
# height minus the quiet zone above and below. Rendering is snapped to whole pixels so that
# anti-aliasing does not blur the bars.
Func bc_createsvg(ncellsize, nheight, nquietzone)

	If isnull(ncellsize) ncellsize = 2 Ok 
	If isnull(nheight) nheight = 60 Ok 
	If isnull(nquietzone) nquietzone = 20 Ok 
	ntotalwidth = $bcwidth*ncellsize+nquietzone*2
	nbartop = nquietzone 
	nbarheight = nheight-nquietzone*2
	If nbarheight < 1 nbarheight = 1 Ok 
	csvg = '<svg xmlns="http://www.w3.org/2000/svg"'
	csvg += ' width="'+ntotalwidth+'"'
	csvg += ' height="'+nheight+'"'
	csvg += ' viewBox="0 0 '+ntotalwidth+" "+nheight+'"'
	csvg += ' shape-rendering="crispEdges">'
	csvg += '<rect width="100%" height="100%" fill="white"/>'
	nxposition = nquietzone 
	For npos = 1 To $bcwidth 
		If substr($bcflat, npos, 1) = "1"
			csvg += '<rect x="'+nxposition+'" y="'+nbartop+'" width="'+ncellsize+'" height="'+nbarheight+'" fill="black"/>'
		Ok 
		nxposition += ncellsize 
	Next 
	Return csvg+"</svg>"
	
# Draws the symbol with block characters, over as many lines as the requested height suggests.
# The quiet zone is converted from pixels to characters so the margin keeps the same width.
Func bc_createascii(ncellsize, nheight, nquietzone)

	If isnull(ncellsize) ncellsize = 2 Ok 
	If isnull(nheight) nheight = 60 Ok 
	If isnull(nquietzone) nquietzone = 20 Ok 
	nmarginchars = floor(nquietzone/ncellsize)
	cline = ""
	For npos = 1 To $bcwidth 
		If substr($bcflat, npos, 1) = "1" cline += "█" Else cline += " " Ok 
	Next 
	cfullline = copy(" ", nmarginchars)+cline+copy(" ", nmarginchars)+nl 
	nlines = floor(nheight/10)
	If nlines < 4 nlines = 4 Ok 
	cresult = ""
	For npos = 1 To nlines cresult += cfullline Next 
	Return cresult 
	
# The modules as one line of "0 " and "1 " values, quiet zone included: the symbol with no
# rendering, for a caller that wants to check the bars itself.
Func bc_creatematrix(ncellsize, nquietzone)

	If isnull(ncellsize) ncellsize = 2 Ok 
	If isnull(nquietzone) nquietzone = 20 Ok 
	nmarginmodules = floor(nquietzone/ncellsize)
	cline = copy("0 ", nmarginmodules)
	For npos = 1 To $bcwidth cline += substr($bcflat, npos, 1)+" " Next 
	cline += copy("0 ", nmarginmodules)
	Return cline+nl 
	
# What the generator did, as data: the barcode type used, the text actually encoded, the check
# digit, the module count and the warnings.
Func bc_buildinfo()

	ainfo = []
	ainfo[:type] = $bctypeused 
	ainfo[:text] = $bctextclean 
	ainfo[:checksum] = $bcchecksum 
	ainfo[:modules] = $bcwidth 
	ainfo[:warnings] = $bcwarnings 
	Return ainfo 
	
# The same facts as text meant to be read. Returns the report; the command-line block is what
# writes it out.
Func bc_buildstats(ctype, ctext, nchecksum, nmodulecount, ncellsize, nheight, nquietzone)

	ntotalwidth = nmodulecount*ncellsize+nquietzone*2
	cstats = "Barcode Statistics"+nl 
	cstats += "=================="+nl 
	cstats += "Type: "+ctype+nl 
	cstats += "Input: "+ctext+nl 
	cstats += "Checksum: "+nchecksum+nl 
	cstats += "Modules: "+nmodulecount+nl 
	cstats += "Cell Size: "+ncellsize+" px"+nl 
	cstats += "Height: "+nheight+" px"+nl 
	cstats += "Quiet Zone: "+nquietzone+" px"+nl 
	cstats += "Width: "+ntotalwidth+" px"+nl 
	Return cstats 
	
# Entry point. Fills in the arguments left out from the globals, prepares the symbol once,
# then builds only the parts asked for.
Func bc_generate(ctext, ctype, ncellsize, nheight, nquietzone, awant)

	If isnull(ctext) ctext = $bctext Ok 
	If isnull(ctype) ctype = $bctype Ok 
	If isnull(ncellsize) ncellsize = $bccellsize Ok 
	If isnull(nheight) nheight = $bcheight Ok 
	If isnull(nquietzone) nquietzone = $bcquietzone Ok 
	If isnull(awant) awant = ["svg", "ascii", "matrix", "stats", "info"] Ok 
	bc_init(ctext, ctype)
	bc_genmodules()
	aresult = []
	If find(awant, "svg") aresult[:svg] = bc_createsvg(ncellsize, nheight, nquietzone) Ok 
	If find(awant, "ascii") aresult[:ascii] = bc_createascii(ncellsize, nheight, nquietzone) Ok 
	If find(awant, "matrix") aresult[:matrix] = bc_creatematrix(ncellsize, nquietzone) Ok 
	If find(awant, "stats")
		aresult[:stats] = bc_buildstats($bctypeused, $bctextclean, 
		$bcchecksum, $bcwidth, 
		ncellsize, nheight, nquietzone)
	Ok 
	If find(awant, "info") aresult[:info] = bc_buildinfo() Ok 
	Return aresult 
	