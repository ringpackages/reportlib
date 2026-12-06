# ringqr.ring - QR Code generator in pure Ring: QR Code Model 2 (ISO/IEC 18004), versions 1
# to 40, error correction levels L, M, Q and H.
#
# USAGE
#   aresult = qr_generate(ctext, cmode, cec, ncellsize, nmargin, awant)
#     ctext      the text to encode
#     cmode      "Numeric" | "AlphaNum" | "Byte"
#                "AUTO"     pick the mode that packs the text most tightly
#                left out   use $qrencodingmode
#     cec        error correction level "L", "M", "Q" or "H". A higher level survives more
#                damage and leaves less room for data at the same version
#     ncellsize  the side of one module - one square of the symbol - in pixels
#     nmargin    the quiet zone, the blank margin around the symbol, in pixels
#     awant      parts to build: "svg", "ascii", "matrix", "stats", "info"
#   Pass null for any argument to take its global default. If the mode named cannot carry
#   the text, a wider one is used instead and a warning is recorded.
#
# RESULT, one key per part asked for:
#   :svg      the symbol as a complete <svg> element, drawn as a single path
#   :ascii    the symbol drawn with block characters, two per module so that it stays square
#   :matrix   one line of "0 " and "1 " per row, quiet zone included
#   :stats    the same numbers as a report to read
#   :info     [:mode] the mode used, [:ec], [:version] 1 to 40, [:mask] the pattern 0 to 7
#             chosen, [:modules] the side in modules, [:warnings]
#
# The library prints nothing and writes no file. Warnings go to [:info][:warnings], and the
# caller decides whether to show them. Only the command-line block below writes to disk.
#
# Optional arguments are tested with isnull(), not with '= null': in Ring null is the empty
# string and 0 = "" is true, so '= null' would read a margin of zero as "not given".
#
# HOW A SYMBOL IS BUILT, in the order the code does it. The text is checked against the mode
# and moved to a wider one if it does not fit, then written into a bit buffer with its mode
# indicator and character count. The smallest version that holds those bits is chosen, the
# buffer is padded to that capacity and split into Reed-Solomon blocks, each with its parity
# bytes, and data and parity are interleaved as the standard requires. The fixed patterns go
# down next (finders, separators, timing, alignment) and the data is written into what is
# left, two columns at a time from the bottom right, up one pair of columns and down the
# next. Finally each of the eight masks is applied in turn, scored by the four penalty rules,
# and the best one is kept.
#
# ARITHMETIC. Reed-Solomon works in GF(256), a set of 256 values with its own addition and
# multiplication. $qrexptable and $qrlogtable are built once when this file is loaded, so
# that a multiplication becomes an addition of two logarithms. $qrloopindex is the index of
# those three loops, and it carries the $qr prefix like every other global here: in Ring a
# bare name assigned at the top level is a global, and one called 'i' would collide with
# whatever the caller keeps in a name of its own.
#
# GLOBALS holding the defaults: $qrtext, $qrencodingmode, $qrerrorcorrection, $qrcellsize,
# $qrquietzone, $qrstats. The other $qr globals are the standard's tables and the state of
# the symbol being built. Requires stdlibcore.ring.
Load "stdlibcore.ring"
$qrtext = "Hello World!"
$qrencodingmode = "Numeric"
$qrerrorcorrection = "L"
$qrcellsize = 4
$qrquietzone = 16
$qrstats = 1
$qrwarnings = []
$qrmodeslist = [:numeric = 1, :alphanum = 2, :byte = 4]
$qrerrorcorrectionlevelslist = [:l = 1, :m = 0, :q = 3, :h = 2]
$qrrsblocktable = [
	[1, 26, 19], [1, 26, 16], [1, 26, 13], [1, 26, 9], 
	[1, 44, 34], [1, 44, 28], [1, 44, 22], [1, 44, 16], 
	[1, 70, 55], [1, 70, 44], [2, 35, 17], [2, 35, 13], 
	[1, 100, 80], [2, 50, 32], [2, 50, 24], [4, 25, 9], 
	[1, 134, 108], [2, 67, 43], [2, 33, 15, 2, 34, 16], [2, 33, 11, 2, 34, 12], 
	[2, 86, 68], [4, 43, 27], [4, 43, 19], [4, 43, 15], 
	[2, 98, 78], [4, 49, 31], [2, 32, 14, 4, 33, 15], [4, 39, 13, 1, 40, 14], 
	[2, 121, 97], [2, 60, 38, 2, 61, 39], [4, 40, 18, 2, 41, 19], [4, 40, 14, 2, 41, 15], 
	[2, 146, 116], [3, 58, 36, 2, 59, 37], [4, 36, 16, 4, 37, 17], [4, 36, 12, 4, 37, 13], 
	[2, 86, 68, 2, 87, 69], [4, 69, 43, 1, 70, 44], [6, 43, 19, 2, 44, 20], [6, 43, 15, 2, 44, 16], 
	[4, 101, 81], [1, 80, 50, 4, 81, 51], [4, 50, 22, 4, 51, 23], [3, 36, 12, 8, 37, 13], 
	[2, 116, 92, 2, 117, 93], [6, 58, 36, 2, 59, 37], [4, 46, 20, 6, 47, 21], [7, 42, 14, 4, 43, 15], 
	[4, 133, 107], [8, 59, 37, 1, 60, 38], [8, 44, 20, 4, 45, 21], [12, 33, 11, 4, 34, 12], 
	[3, 145, 115, 1, 146, 116], [4, 64, 40, 5, 65, 41], [11, 36, 16, 5, 37, 17], [11, 36, 12, 5, 37, 13], 
	[5, 109, 87, 1, 110, 88], [5, 65, 41, 5, 66, 42], [5, 54, 24, 7, 55, 25], [11, 36, 12, 7, 37, 13], 
	[5, 122, 98, 1, 123, 99], [7, 73, 45, 3, 74, 46], [15, 43, 19, 2, 44, 20], [3, 45, 15, 13, 46, 16], 
	[1, 135, 107, 5, 136, 108], [10, 74, 46, 1, 75, 47], [1, 50, 22, 15, 51, 23], [2, 42, 14, 17, 43, 15], 
	[5, 150, 120, 1, 151, 121], [9, 69, 43, 4, 70, 44], [17, 50, 22, 1, 51, 23], [2, 42, 14, 19, 43, 15], 
	[3, 141, 113, 4, 142, 114], [3, 70, 44, 11, 71, 45], [17, 47, 21, 4, 48, 22], [9, 39, 13, 16, 40, 14], 
	[3, 135, 107, 5, 136, 108], [3, 67, 41, 13, 68, 42], [15, 54, 24, 5, 55, 25], [15, 43, 15, 10, 44, 16], 
	[4, 144, 116, 4, 145, 117], [17, 68, 42], [17, 50, 22, 6, 51, 23], [19, 46, 16, 6, 47, 17], 
	[2, 139, 111, 7, 140, 112], [17, 74, 46], [7, 54, 24, 16, 55, 25], [34, 37, 13], 
	[4, 151, 121, 5, 152, 122], [4, 75, 47, 14, 76, 48], [11, 54, 24, 14, 55, 25], [16, 45, 15, 14, 46, 16], 
	[6, 147, 117, 4, 148, 118], [6, 73, 45, 14, 74, 46], [11, 54, 24, 16, 55, 25], [30, 46, 16, 2, 47, 17], 
	[8, 132, 106, 4, 133, 107], [8, 75, 47, 13, 76, 48], [7, 54, 24, 22, 55, 25], [22, 45, 15, 13, 46, 16], 
	[10, 142, 114, 2, 143, 115], [19, 74, 46, 4, 75, 47], [28, 50, 22, 6, 51, 23], [33, 46, 16, 4, 47, 17], 
	[8, 152, 122, 4, 153, 123], [22, 73, 45, 3, 74, 46], [8, 53, 23, 26, 54, 24], [12, 45, 15, 28, 46, 16], 
	[3, 147, 117, 10, 148, 118], [3, 73, 45, 23, 74, 46], [4, 54, 24, 31, 55, 25], [11, 45, 15, 31, 46, 16], 
	[7, 146, 116, 7, 147, 117], [21, 73, 45, 7, 74, 46], [1, 53, 23, 37, 54, 24], [19, 45, 15, 26, 46, 16], 
	[5, 145, 115, 10, 146, 116], [19, 75, 47, 10, 76, 48], [15, 54, 24, 25, 55, 25], [23, 45, 15, 25, 46, 16], 
	[13, 145, 115, 3, 146, 116], [2, 74, 46, 29, 75, 47], [42, 54, 24, 1, 55, 25], [23, 45, 15, 28, 46, 16], 
	[17, 145, 115], [10, 74, 46, 23, 75, 47], [10, 54, 24, 35, 55, 25], [19, 45, 15, 35, 46, 16], 
	[17, 145, 115, 1, 146, 116], [14, 74, 46, 21, 75, 47], [29, 54, 24, 19, 55, 25], [11, 45, 15, 46, 46, 16], 
	[13, 145, 115, 6, 146, 116], [14, 74, 46, 23, 75, 47], [44, 54, 24, 7, 55, 25], [59, 46, 16, 1, 47, 17], 
	[12, 151, 121, 7, 152, 122], [12, 75, 47, 26, 76, 48], [39, 54, 24, 14, 55, 25], [22, 45, 15, 41, 46, 16], 
	[6, 151, 121, 14, 152, 122], [6, 75, 47, 34, 76, 48], [46, 54, 24, 10, 55, 25], [2, 45, 15, 64, 46, 16], 
	[17, 152, 122, 4, 153, 123], [29, 74, 46, 14, 75, 47], [49, 54, 24, 10, 55, 25], [24, 45, 15, 46, 46, 16], 
	[4, 152, 122, 18, 153, 123], [13, 74, 46, 32, 75, 47], [48, 54, 24, 14, 55, 25], [42, 45, 15, 32, 46, 16], 
	[20, 147, 117, 4, 148, 118], [40, 75, 47, 7, 76, 48], [43, 54, 24, 22, 55, 25], [10, 45, 15, 67, 46, 16], 
	[19, 148, 118, 6, 149, 119], [18, 75, 47, 31, 76, 48], [34, 54, 24, 34, 55, 25], [20, 45, 15, 61, 46, 16]
]
$qrexptable = list(256)
$qrlogtable = list(256)
For $qrloopindex = 0 To 7 $qrexptable[$qrloopindex+1] = 1<<$qrloopindex Next 
For $qrloopindex = 8 To 255 $qrexptable[$qrloopindex+1] = $qrexptable[$qrloopindex-3]^$qrexptable[$qrloopindex-4]^$qrexptable[$qrloopindex-5]^$qrexptable[$qrloopindex-7] Next 
For $qrloopindex = 0 To 254 $qrlogtable[$qrexptable[$qrloopindex+1]] = $qrloopindex Next 
$qrmodules = []
$qrmodulesbase = null 
$qrmodulecount = 0
$qrtypenumber = 0
$qrerrorcorrectionlevel = 0
$qrdatalist = []
$qrdatacache = null 
$qrbestmaskpattern = 0
$qrrsgencache = list(30)
$qrpad0 = 0xec
$qrpad1 = 0x11
# Run this file directly and it works as a small tool, so the library can be tried without
# writing a program:  ring ringqr.ring "https://example.com" AUTO M 4 16
# With no arguments it prints the current defaults and uses them. It writes qr_image.svg,
# qr_ascii.txt, qr_matrix.txt and, when $qrstats is on, qr_stats.txt into the current folder.
If ismainsourcefile()
	aarguments = apparguments()
	nargumentcount = len(aarguments)
	If nargumentcount = 0
		? "" ? "--- QR GENERATOR: Tutorial & Usage ---"
		? 'Usage: ring ringqr.ring ["text"] [mode] [ec] [cellsize] [margin]'
		? 'Example: ring ringqr.ring "Hello World!" Numeric L 4 16'
		? "" ? " - Note: 'Numeric' is the default to show auto-fallback if text is non-numeric."
		? "" ? "Applying current default settings:"
		? " - Text: "+'"'+$qrtext+'"'
		? " - Mode: "+$qrencodingmode+" (Numeric|AlphaNum|Byte)"
		? " - Error Correction: "+$qrerrorcorrection+" (L|M|Q|H)"
		? " - Cell Size: "+$qrcellsize+" (px)"
		? " - Quiet Zone (margin): "+$qrquietzone+" (px)"
		? "---------------------------------------"
	Else 
		If nargumentcount >= 1 $qrtext = aarguments[1] Ok 
		If nargumentcount >= 2 $qrencodingmode = aarguments[2] Ok 
		If nargumentcount >= 3 $qrerrorcorrection = aarguments[3] Ok 
		If nargumentcount >= 4 $qrcellsize = number(aarguments[4]) Ok 
		If nargumentcount >= 5 $qrquietzone = number(aarguments[5]) Ok 
	Ok 
	awantedparts = ["svg", "ascii", "matrix", "info"]
	If $qrstats add(awantedparts, "stats") Ok 
	aoutput = qr_generate($qrtext, $qrencodingmode, $qrerrorcorrection, $qrcellsize, $qrquietzone, awantedparts)
	For cwarning In aoutput[:info][:warnings] ? cwarning Next 
	write("qr_image.svg", aoutput[:svg])
	write("qr_ascii.txt", aoutput[:ascii])
	write("qr_matrix.txt", aoutput[:matrix])
	If $qrstats write("qr_stats.txt", aoutput[:stats]) Ok 
	? "QR Code generation complete."
	? "Files created:" ? " - qr_image.svg" ? " - qr_ascii.txt" ? " - qr_matrix.txt"
	If $qrstats ? " - qr_stats.txt" Ok 
Ok 

# The logarithm of a value in GF(256), read from the table built when this file loaded.
# Multiplying two values becomes adding their logarithms.
Func qr_glog(nvalue)

	Return $qrlogtable[nvalue]
	
# The value whose logarithm is nexponent, the inverse of qr_glog. The exponent is brought
# back into range first: the field repeats every 255 steps, and a sum of two logarithms can
# run past that.
Func qr_gexp(nexponent)

	While nexponent < 0 nexponent += 255 End 
	While nexponent >= 256 nexponent -= 255 End 
	Return $qrexptable[nexponent+1]
	
# How many bits the value occupies, that is the position of its highest set bit: the degree
# of the polynomial the BCH division works on.
Func qr_getbchdigit(nvalue)

	nbitlength = 0
	While nvalue != 0 nbitlength++nvalue = nvalue>>1 End 
	Return nbitlength 
	
# The fifteen bits of the format information: five bits of error correction level and mask,
# ten bits of BCH error correction, then a fixed mask so that an all-zero format cannot come
# out blank. The symbol carries this twice, in two places, because a symbol that loses it
# cannot be read at all.
Func qr_getbchtypeinfo(nvalue)

	nremainder = nvalue<<10
	nbch1335 = qr_getbchdigit(1335)
	While qr_getbchdigit(nremainder)-nbch1335 >= 0
		nremainder = nremainder^(1335<<(qr_getbchdigit(nremainder)-nbch1335))
	End 
	Return ((nvalue<<10)|nremainder)^21521
	
# The eighteen bits of the version information, carried only by version 7 and above: six
# bits of version plus twelve of BCH.
Func qr_getbchtypenumber(nvalue)

	nremainder = nvalue<<12
	nbch7973 = qr_getbchdigit(7973)
	While qr_getbchdigit(nremainder)-nbch7973 >= 0
		nremainder = nremainder^(7973<<(qr_getbchdigit(nremainder)-nbch7973))
	End 
	Return (nvalue<<12)|nremainder 
	
# Where the alignment patterns go for this version, as the row and column centres given by
# the standard. Version 1 has none; each version above it has its own table, and a pattern
# sits at every crossing of these coordinates except where a finder already is.
Func qr_getpatternposition(nversion)

	apositions = [
		[], [6, 18], [6, 22], [6, 26], [6, 30], [6, 34], 
		[6, 22, 38], [6, 24, 42], [6, 26, 46], [6, 28, 50], 
		[6, 30, 54], [6, 32, 58], [6, 34, 62], [6, 26, 46, 66], 
		[6, 26, 48, 70], [6, 26, 50, 74], [6, 30, 54, 78], 
		[6, 30, 56, 82], [6, 30, 58, 86], [6, 34, 62, 90], 
		[6, 28, 50, 72, 94], [6, 26, 50, 74, 98], [6, 30, 54, 78, 102], 
		[6, 28, 54, 80, 106], [6, 32, 58, 84, 110], [6, 30, 58, 86, 114], 
		[6, 34, 62, 90, 118], [6, 26, 50, 74, 98, 122], [6, 30, 54, 78, 102, 126], 
		[6, 26, 52, 78, 104, 130], [6, 30, 56, 82, 108, 134], [6, 34, 60, 86, 112, 138], 
		[6, 30, 58, 86, 114, 142], [6, 34, 62, 90, 118, 146], [6, 30, 54, 78, 102, 126, 150], 
		[6, 24, 50, 76, 102, 128, 154], [6, 28, 54, 80, 106, 132, 158], [6, 32, 58, 84, 110, 136, 162], 
		[6, 26, 54, 82, 110, 138, 166], [6, 30, 58, 86, 114, 142, 170]
	]
	Return apositions[nversion]
	
# The eight mask rules of the standard: each one says, for a module at a given row and
# column, whether its colour is flipped. Masking breaks up long runs and large areas of a
# single colour, which are what a reader trips on.
Func qr_maskfunc(nmaskpattern, nrow, ncol)

	Switch nmaskpattern 
	On 0 Return (nrow+ncol)%2 = 0
	On 1 Return nrow%2 = 0
	On 2 Return ncol%3 = 0
	On 3 Return (nrow+ncol)%3 = 0
	On 4 Return (floor(nrow/2)+floor(ncol/3))%2 = 0
	On 5 Return ((nrow*ncol)%2+(nrow*ncol)%3) = 0
	On 6 Return (((nrow*ncol)%2+(nrow*ncol)%3)%2) = 0
	On 7 Return (((nrow*ncol)%3+(nrow+ncol)%2)%2) = 0
	Off 
	Return false 
	
# Starts a new symbol: version (0 means "choose the smallest that fits"), error correction
# level, and an empty data list. The cached codewords belong to the previous symbol and are
# dropped.
Func qr_init(nversion, cerrorlevel)

	$qrtypenumber = nversion 
	$qrerrorcorrectionlevel = $qrerrorcorrectionlevelslist[cerrorlevel]
	$qrdatalist = []
	$qrdatacache = null 
	
# Adds one segment of data with its mode; a QR symbol may carry several segments in
# different modes. The cached codewords are dropped, as in qr_init.
Func qr_adddata(cdata, cmode)

	add($qrdatalist, [$qrmodeslist[cmode], cdata, cmode])
	$qrdatacache = null 
	
# How long the segment counts as: characters for Numeric and AlphaNum, bytes for Byte - not
# the same thing once the text is not plain ASCII.
Func qr_getdatalength(cdata, cmode, nversion)

	If cmode = "Byte" Return len(qr_stringtobytes(cdata)) Ok 
	Return len(cdata)
	
# How many bits the character count field takes. It depends on the mode and on the version
# band - 1 to 9, 10 to 26, 27 to 40 - and getting it wrong shifts every bit that follows, so
# the bands are written out exactly as the standard gives them.
Func qr_getlengthinbits(nmode, nversion)

	If 1 <= nversion And nversion < 10
		Switch nmode 
		On $qrmodeslist[:numeric] Return 10
		On $qrmodeslist[:alphanum] Return 9
		On $qrmodeslist[:byte] Return 8
		Off 
	Elseif nversion < 27
		Switch nmode 
		On $qrmodeslist[:numeric] Return 12
		On $qrmodeslist[:alphanum] Return 11
		On $qrmodeslist[:byte] Return 16
		Off 
	Elseif nversion < 41
		Switch nmode 
		On $qrmodeslist[:numeric] Return 14
		On $qrmodeslist[:alphanum] Return 13
		On $qrmodeslist[:byte] Return 16
		Off 
	Ok 
	
# Chooses the version and builds the symbol: it encodes the data for version 1 upwards and
# keeps the first whose capacity holds the bits, so the symbol is the smallest that fits.
# Then it picks the best mask and draws the final image.
Func qr_make()

	If $qrtypenumber < 1 $qrtypenumber = 1 Ok 
	For nversion = 1 To 40
		arsblocks = qr_getrsblocks(nversion, $qrerrorcorrectionlevel)
		abuffer = qr_newbitbuffer()
		For adataentry In $qrdatalist 
			qr_bufferput(abuffer, adataentry[1], 4)
			qr_bufferput(abuffer, qr_getdatalength(adataentry[2], adataentry[3], nversion), qr_getlengthinbits(adataentry[1], nversion))
			qr_writedatatobuffer(abuffer, adataentry[3], adataentry[2])
		Next 
		ntotalcapacity = 0
		For ablock In arsblocks ntotalcapacity += ablock[2] Next 
		If qr_buffergetlength(abuffer) <= ntotalcapacity*8
			$qrtypenumber = nversion 
			Exit 
		Ok 
	Next 
	nbestmask = qr_getbestmaskpattern()
	$qrbestmaskpattern = nbestmask 
	qr_makeimpl(false, nbestmask)
	
# A bit buffer: the bytes built so far, plus how many bits of the last one are in use.
Func qr_newbitbuffer()

	Return [:buffer = [], :length = 0]
	
# Appends the low nbitcount bits of the value, most significant first, which is the bit
# order the standard uses throughout.
Func qr_bufferput(abuffer, nvalue, nbitcount)

	For nbit = 1 To nbitcount 
		qr_bufferputbit(abuffer, (nvalue>>(nbitcount-nbit))&1 = 1)
	Next 
	
# Appends one bit, starting a new byte when the current one is full. A set bit is written
# by or-ing a mask that walks from the high end of the byte down.
Func qr_bufferputbit(abuffer, bbit)

	nbyteindex = floor(abuffer[:length]/8)+1
	If nbyteindex > len(abuffer[:buffer]) add(abuffer[:buffer], 0) Ok 
	If bbit abuffer[:buffer][nbyteindex] = abuffer[:buffer][nbyteindex]|(0x80>>(abuffer[:length]%8)) Ok 
	abuffer[:length]++
	
# How many bits are in the buffer, not how many bytes: padding and capacity are counted in
# bits.
Func qr_buffergetlength(abuffer)

	Return abuffer[:length]
	
# Encodes the text into the buffer according to its mode. Numeric packs three digits into
# ten bits, with four or seven bits for a remainder of one or two digits; AlphaNum packs two
# characters into eleven bits, six for an odd last one; Byte writes each byte as it is.
Func qr_writedatatobuffer(abuffer, cmode, cdata)

	If cmode = "Numeric"
		ntextlength = len(cdata)
		$qrloopindex = 1
		While $qrloopindex+2 <= ntextlength 
			qr_bufferput(abuffer, qr_strtonum(cdata, $qrloopindex, 3), 10)
			$qrloopindex += 3
		End 
		If $qrloopindex <= ntextlength 
			If ntextlength-$qrloopindex+1 = 1 qr_bufferput(abuffer, qr_strtonum(cdata, $qrloopindex, 1), 4)
			Elseif ntextlength-$qrloopindex+1 = 2 qr_bufferput(abuffer, qr_strtonum(cdata, $qrloopindex, 2), 7)
			Ok 
		Ok 
	Elseif cmode = "AlphaNum"
		ntextlength = len(cdata)
		$qrloopindex = 1
		While $qrloopindex+1 <= ntextlength 
			qr_bufferput(abuffer, qr_getalphacode(cdata[$qrloopindex])*45+qr_getalphacode(cdata[$qrloopindex+1]), 11)
			$qrloopindex += 2
		End 
		If $qrloopindex <= ntextlength qr_bufferput(abuffer, qr_getalphacode(cdata[$qrloopindex]), 6) Ok 
	Elseif cmode = "Byte"
		For nbyte In qr_stringtobytes(cdata) qr_bufferput(abuffer, nbyte, 8) Next 
	Ok 
	
# A run of digits read as a number: the piece Numeric mode packs.
Func qr_strtonum(ctext, nstart, ncount)

	Return number(substr(ctext, nstart, ncount))
	
# The AlphaNum code of a character. The alphabet is 45 characters (the digits, upper case,
# and the nine punctuation marks space $ % * + - . / :), small enough that two of them fit
# into eleven bits.
Func qr_getalphacode(cchar)

	nasciicode = ascii(cchar)
	If nasciicode >= 48 And nasciicode <= 57 Return nasciicode-48
	Elseif nasciicode >= 65 And nasciicode <= 90 Return nasciicode-55
	Elseif cchar = " " Return 36
	Elseif cchar = "$" Return 37
	Elseif cchar = "%" Return 38
	Elseif cchar = "*" Return 39
	Elseif cchar = "+" Return 40
	Elseif cchar = "-" Return 41
	Elseif cchar = "." Return 42
	Elseif cchar = "/" Return 43
	Elseif cchar = ":" Return 44
	Ok 
	
# The bytes of the text, which is what Byte mode encodes.
Func qr_stringtobytes(ctext)

	Return str2asciilist(ctext)
	
# The Reed-Solomon block layout for this version and level, from the standard's table: how
# many blocks, and for each one its total and its data codeword count. The difference between
# the two is how many parity codewords the block carries. Larger symbols are split into
# several blocks, so that damage concentrated in one place does not use up the correction
# capacity of the whole symbol.
Func qr_getrsblocks(nversion, nerrorlevel)

	Switch nerrorlevel 
	On 1 necoffset = 0
	On 0 necoffset = 1
	On 3 necoffset = 2
	On 2 necoffset = 3
	Off 
	nrowindex = (nversion-1)*4+necoffset+1
	ablockspec = $qrrsblocktable[nrowindex]
	ablocks = []
	ngroupcount = floor(len(ablockspec)/3)
	For ngroup = 1 To ngroupcount 
		nblockcount = ablockspec[ngroup*3-2]
		ntotalcount = ablockspec[ngroup*3-1]
		ndatacount = ablockspec[ngroup*3]
		For nblock = 1 To nblockcount add(ablocks, [ntotalcount, ndatacount]) Next 
	Next 
	Return ablocks 
	
# Prepares an empty grid of the size the version calls for - 4 x version + 17 modules per
# side - and lays down the patterns that are not data: the three finders at the corners, the
# alignment patterns and the timing rows. Every other module is left unset, and unset is how
# the data mapping knows where it may write.
Func qr_initmodules()

	$qrmodulecount = $qrtypenumber*4+17
	$qrmodules = []
	For nrow = 1 To $qrmodulecount 
		add($qrmodules, [])
		For ncol = 1 To $qrmodulecount add($qrmodules[nrow], null) Next 
	Next 
	qr_setuppositionprobepattern(0, 0)
	qr_setuppositionprobepattern($qrmodulecount-7, 0)
	qr_setuppositionprobepattern(0, $qrmodulecount-7)
	qr_setuppositionadjustpattern()
	qr_setuptimingpattern()
	
# The symbol with everything except the data and the mask. It is built once and kept, so the
# eight mask candidates all start from the same grid.
Func qr_makebase()

	qr_initmodules()
	If $qrtypenumber >= 7 qr_setuptypenumber(true) Ok 
	If isnull($qrdatacache) $qrdatacache = qr_createdata($qrtypenumber, $qrerrorcorrectionlevel) Ok 
	$qrmodulesbase = $qrmodules 
	
# Builds the whole symbol with one given mask. In test mode the format information is written
# with the bits that mark a trial, which is what the mask scoring needs.
Func qr_makeimpl(btest, nmaskpattern)

	qr_initmodules()
	qr_setuptypeinfo(btest, nmaskpattern)
	If $qrtypenumber >= 7 qr_setuptypenumber(btest) Ok 
	If isnull($qrdatacache) $qrdatacache = qr_createdata($qrtypenumber, $qrerrorcorrectionlevel) Ok 
	qr_mapdata($qrdatacache, nmaskpattern)
	
# One finder pattern: the 7x7 square of concentric rings at a corner, plus the one-module
# separator around it. Three corners carry one and the fourth does not, which is how a reader
# finds the symbol and tells which way round it is.
Func qr_setuppositionprobepattern(nrow, ncol)

	For nrowoffset = -1 To 7
		If isbetween(nrow+nrowoffset, 0, $qrmodulecount-1)
			For ncoloffset = -1 To 7
				If isbetween(ncol+ncoloffset, 0, $qrmodulecount-1)
					bisdark = ((nrowoffset >= 0) And (nrowoffset <= 6) And ((ncoloffset = 0) Or (ncoloffset = 6))) Or ((ncoloffset >= 0) And (ncoloffset <= 6) And ((nrowoffset = 0) Or (nrowoffset = 6))) Or ((nrowoffset >= 2) And (nrowoffset <= 4) And (ncoloffset >= 2) And (ncoloffset <= 4))
					$qrmodules[nrow+nrowoffset+1][ncol+ncoloffset+1] = bisdark 
				Ok 
			Next 
		Ok 
	Next 
	
# The alignment patterns: 5x5 targets at the crossings given by the version's table, laid
# down only where the grid is still empty so that they never overwrite a finder. They let a
# reader correct for a symbol that is bent or seen at an angle.
Func qr_setuppositionadjustpattern()

	apositions = qr_getpatternposition($qrtypenumber)
	If len(apositions) = 0 Return Ok 
	npositioncount = len(apositions)
	For nrowindex = 1 To npositioncount 
		For ncolindex = 1 To npositioncount 
			nrow = apositions[nrowindex]
			ncol = apositions[ncolindex]
			If isnull($qrmodules[nrow+1][ncol+1])
				For nrowoffset = -2 To 2
					For ncoloffset = -2 To 2
						If nrowoffset = -2 Or nrowoffset = 2 Or ncoloffset = -2 Or ncoloffset = 2 Or (nrowoffset = 0 And ncoloffset = 0)
							$qrmodules[nrow+nrowoffset+1][ncol+ncoloffset+1] = true 
						Else 
							$qrmodules[nrow+nrowoffset+1][ncol+ncoloffset+1] = false 
						Ok 
					Next 
				Next 
			Ok 
		Next 
	Next 
	
# The two timing lines, one row and one column of alternating modules running between the
# finders. A reader measures the module size against them.
Func qr_setuptimingpattern()

	For nrow = 8 To $qrmodulecount-9
		If isnull($qrmodules[nrow+1][7])
			$qrmodules[nrow+1][7] = (nrow%2 = 0)
		Ok 
	Next 
	For ncol = 8 To $qrmodulecount-9
		If isnull($qrmodules[7][ncol+1])
			$qrmodules[7][ncol+1] = (ncol%2 = 0)
		Ok 
	Next 
	
# The version information, written twice near two of the finders. Only version 7 and above
# carries it; below that the size alone gives the version.
Func qr_setuptypenumber(btest)

	nbits = qr_getbchtypenumber($qrtypenumber)
	For nbit = 0 To 17
		bmodule = (! btest And ((nbits>>nbit)&1) = 1)
		$qrmodules[floor(nbit/3)+1][nbit%3+$qrmodulecount-10] = bmodule 
		$qrmodules[nbit%3+$qrmodulecount-10][floor(nbit/3)+1] = bmodule 
	Next 
	
# The format information - error correction level and mask - written twice: once around the
# top left finder, once split between the other two, because a symbol that loses this field
# cannot be decoded. The single always-dark module is written here too.
Func qr_setuptypeinfo(btest, nmaskpattern)

	nformatdata = ($qrerrorcorrectionlevel<<3)|nmaskpattern 
	nbits = qr_getbchtypeinfo(nformatdata)
	For nbit = 0 To 14
		bmodule = (! btest And ((nbits>>nbit)&1) = 1)
		If nbit < 6
			$qrmodules[nbit+1][9] = bmodule 
		Elseif nbit < 8
			$qrmodules[nbit+2][9] = bmodule 
		Else 
			$qrmodules[$qrmodulecount-14+nbit][9] = bmodule 
		Ok 
	Next 
	For nbit = 0 To 14
		bmodule = (! btest And ((nbits>>nbit)&1) = 1)
		If nbit < 8
			$qrmodules[9][$qrmodulecount-nbit] = bmodule 
		Elseif nbit = 8
			$qrmodules[9][8] = bmodule 
		Else 
			$qrmodules[9][15-nbit] = bmodule 
		Ok 
	Next 
	$qrmodules[$qrmodulecount-7][9] = (! btest)
	
# Writes the codewords into the symbol, along the path the standard prescribes: two columns
# at a time from the bottom right, up one pair of columns and down the next, skipping the
# modules already taken by the fixed patterns and skipping the vertical timing line
# altogether. Each bit is flipped or not according to the mask before it is placed.
Func qr_mapdata(adata, nmaskpattern)

	nstep = -1
	nrow = $qrmodulecount-1
	nbitindex = 7
	nbyteindex = 1
	ndatalength = len(adata)
	ncol = $qrmodulecount-1
	While ncol > 0
		If ncol = 6 ncol -= 1 Ok 
		While true 
			For ncoloffset = 0 To 1
				If isnull($qrmodules[nrow+1][ncol-ncoloffset+1])
					bdark = false 
					If nbyteindex <= ndatalength 
						bdark = ((adata[nbyteindex]>>nbitindex)&1) = 1
					Ok 
					If qr_maskfunc(nmaskpattern, nrow, ncol-ncoloffset) bdark = ! bdark Ok 
					$qrmodules[nrow+1][ncol-ncoloffset+1] = bdark 
					nbitindex--
					If nbitindex = -1 nbyteindex++nbitindex = 7 Ok 
				Ok 
			Next 
			nrow += nstep 
			If nrow < 0 Or nrow >= $qrmodulecount 
				nrow -= nstep 
				nstep = -nstep 
				Exit 
			Ok 
		End 
		ncol -= 2
	End 
	
# The final codeword stream: the segments encoded, the terminator, padding to a byte
# boundary, then the two alternating pad codewords up to the exact capacity of the version.
# Returns an empty list when the data does not fit, which is how qr_make knows to try a
# larger version.
Func qr_createdata(nversion, nerrorlevel)

	arsblocks = qr_getrsblocks(nversion, nerrorlevel)
	abuffer = qr_newbitbuffer()
	For adataentry In $qrdatalist 
		qr_bufferput(abuffer, adataentry[1], 4)
		qr_bufferput(abuffer, qr_getdatalength(adataentry[2], adataentry[3], nversion), qr_getlengthinbits(adataentry[1], nversion))
		qr_writedatatobuffer(abuffer, adataentry[3], adataentry[2])
	Next 
	ndatacapacity = sumlist(map(arsblocks, func ablock { Return ablock[2]}))
	If qr_buffergetlength(abuffer) > ndatacapacity*8 Return [] Ok 
	If qr_buffergetlength(abuffer)+4 <= ndatacapacity*8 qr_bufferput(abuffer, 0, 4) Ok 
	While qr_buffergetlength(abuffer)%8 != 0 qr_bufferputbit(abuffer, false) End 
	While true 
		If qr_buffergetlength(abuffer) >= ndatacapacity*8 Exit Ok 
		qr_bufferput(abuffer, $qrpad0, 8)
		If qr_buffergetlength(abuffer) >= ndatacapacity*8 Exit Ok 
		qr_bufferput(abuffer, $qrpad1, 8)
	End 
	Return qr_createbytes(abuffer, arsblocks)
	
# Multiplies two polynomials over GF(256): coefficients are multiplied through the log
# tables and combined with exclusive or, which is how addition works in this field.
Func qr_rsmultiplypoly(apoly1, apoly2)

	npoly1length = len(apoly1)
	npoly2length = len(apoly2)
	aproduct = list(npoly1length+npoly2length-1)
	For nindex1 = 1 To npoly1length 
		For nindex2 = 1 To npoly2length 
			aproduct[nindex1+nindex2-1] = aproduct[nindex1+nindex2-1]^qr_gexp(qr_glog(apoly1[nindex1])+qr_glog(apoly2[nindex2]))
		Next 
	Next 
	Return aproduct 
	
# The Reed-Solomon generator polynomial for a given number of parity symbols, built as the
# product of (x - alpha^i). It is cached per size: every block of a symbol uses the same one.
Func qr_rsgetgeneratorpoly(necsymbols)

	If islist($qrrsgencache[necsymbols]) Return $qrrsgencache[necsymbols] Ok 
	agenerator = [1]
	For nindex = 0 To necsymbols-1
		agenerator = qr_rsmultiplypoly(agenerator, [1, $qrexptable[nindex+1]])
	Next 
	$qrrsgencache[necsymbols] = agenerator 
	Return agenerator 
	
# The parity codewords of one block: the data, extended with zeros, divided by the generator
# polynomial in place. The remainder left in the tail is the error correction.
Func rs_encode(adata, necsymbols)

	agenerator = qr_rsgetgeneratorpoly(necsymbols)
	ndatalength = len(adata)
	ngeneratorlength = len(agenerator)
	nmessagelength = ndatalength+necsymbols 
	amessage = list(nmessagelength)
	For nindex = 1 To ndatalength amessage[nindex] = adata[nindex] Next 
	For nindex = ndatalength+1 To nmessagelength amessage[nindex] = 0 Next 
	For nindex = 1 To ndatalength 
		ncoefficient = amessage[nindex]
		If ncoefficient != 0
			For ngenindex = 1 To ngeneratorlength 
				ntarget = nindex+ngenindex-1
				If ntarget <= nmessagelength 
					amessage[ntarget] = amessage[ntarget]^qr_gexp(qr_glog(agenerator[ngenindex])+qr_glog(ncoefficient))
				Ok 
			Next 
		Ok 
	Next 
	aparity = []
	For nindex = ndatalength+1 To nmessagelength add(aparity, amessage[nindex]) Next 
	Return aparity 
	
# Splits the data into blocks, computes the parity of each, and interleaves them: first
# codeword of every block, then second, and so on, parity after data. Interleaving spreads
# damage out - a scratch that would destroy one whole block takes one codeword from each.
Func qr_createbytes(abuffer, arsblocks)

	nbufferlength = len(abuffer[:buffer])
	abufferbytes = []
	For nindex = 1 To nbufferlength add(abufferbytes, abuffer[:buffer][nindex]) Next 
	noffset = 1
	ablocksdata = []
	ablocksparity = []
	For ablock In arsblocks 
		ndatacount = ablock[2]
		ntotalcount = ablock[1]
		necsymbols = ntotalcount-ndatacount 
		ablockdata = []
		For nindex = 1 To ndatacount 
			If noffset <= nbufferlength add(ablockdata, abufferbytes[noffset]) noffset++ Else add(ablockdata, 0) Ok 
		Next 
		add(ablocksdata, ablockdata)
		add(ablocksparity, rs_encode(ablockdata, necsymbols))
	Next 
	ainterleaved = []
	nmaxdatalength = 0
	nmaxparitylength = 0
	ndatablockcount = len(ablocksdata)
	nparityblockcount = len(ablocksparity)
	For nindex = 1 To ndatablockcount 
		If len(ablocksdata[nindex]) > nmaxdatalength nmaxdatalength = len(ablocksdata[nindex]) Ok 
		If len(ablocksparity[nindex]) > nmaxparitylength nmaxparitylength = len(ablocksparity[nindex]) Ok 
	Next 
	For nindex = 1 To nmaxdatalength 
		For nblock = 1 To ndatablockcount 
			If nindex <= len(ablocksdata[nblock]) add(ainterleaved, ablocksdata[nblock][nindex]) Ok 
		Next 
	Next 
	For nindex = 1 To nmaxparitylength 
		For nblock = 1 To nparityblockcount 
			If nindex <= len(ablocksparity[nblock]) add(ainterleaved, ablocksparity[nblock][nindex]) Ok 
		Next 
	Next 
	Return ainterleaved 
	
# Tries all eight masks on the same base grid and keeps the one with the lowest penalty.
Func qr_getbestmaskpattern()

	qr_makebase()
	nminpenalty = 0
	nbestpattern = 0
	For nmask = 0 To 7
		$qrmodules = value($qrmodulesbase)
		qr_setuptypeinfo(true, nmask)
		qr_mapdata($qrdatacache, nmask)
		npenalty = qr_getlostpoint()
		If nmask = 0 Or nminpenalty > npenalty 
			nminpenalty = npenalty 
			nbestpattern = nmask 
		Ok 
	Next 
	Return nbestpattern 
	
# The penalty score of the current grid, by the standard's four rules: runs of five or more
# equal modules in a row or column; 2x2 blocks of one colour; the 1:1:3:1:1 pattern that
# imitates a finder and would mislead a reader; and how far the share of dark modules strays
# from one half. Lower is better.
Func qr_getlostpoint()

	npenalty = 0
	nmodulecount = $qrmodulecount 
	For nrow = 0 To nmodulecount-1
		For ncol = 0 To nmodulecount-1
			nsamecount = 0
			bdark = $qrmodules[nrow+1][ncol+1] = true 
			For nrowoffset = -1 To 1
				For ncoloffset = -1 To 1
					If nrow+nrowoffset >= 0 And nrow+nrowoffset < nmodulecount And 
						ncol+ncoloffset >= 0 And ncol+ncoloffset < nmodulecount And 
						Not (nrowoffset = 0 And ncoloffset = 0)
						If bdark = ($qrmodules[nrow+nrowoffset+1][ncol+ncoloffset+1] = true) nsamecount++ Ok 
					Ok 
				Next 
			Next 
			If nsamecount > 5 npenalty += (3+nsamecount-5) Ok 
		Next 
	Next 
	For nrow = 0 To nmodulecount-2
		For ncol = 0 To nmodulecount-2
			ndarkinblock = 0
			If $qrmodules[nrow+1][ncol+1] = true ndarkinblock++ Ok 
			If $qrmodules[nrow+2][ncol+1] = true ndarkinblock++ Ok 
			If $qrmodules[nrow+1][ncol+2] = true ndarkinblock++ Ok 
			If $qrmodules[nrow+2][ncol+2] = true ndarkinblock++ Ok 
			If ndarkinblock = 0 Or ndarkinblock = 4 npenalty += 3 Ok 
		Next 
	Next 
	For nrow = 0 To nmodulecount-1
		For ncol = 0 To nmodulecount-7
			If $qrmodules[nrow+1][ncol+1] = true And Not ($qrmodules[nrow+1][ncol+2] = true) And $qrmodules[nrow+1][ncol+3] = true And 
				$qrmodules[nrow+1][ncol+4] = true And $qrmodules[nrow+1][ncol+5] = true And Not ($qrmodules[nrow+1][ncol+6] = true) And $qrmodules[nrow+1][ncol+7] = true 
				npenalty += 40
			Ok 
		Next 
	Next 
	For ncol = 0 To nmodulecount-1
		For nrow = 0 To nmodulecount-7
			If $qrmodules[nrow+1][ncol+1] = true And Not ($qrmodules[nrow+2][ncol+1] = true) And $qrmodules[nrow+3][ncol+1] = true And 
				$qrmodules[nrow+4][ncol+1] = true And $qrmodules[nrow+5][ncol+1] = true And Not ($qrmodules[nrow+6][ncol+1] = true) And $qrmodules[nrow+7][ncol+1] = true 
				npenalty += 40
			Ok 
		Next 
	Next 
	ndarkcount = 0
	For nrow = 0 To nmodulecount-1
		For ncol = 0 To nmodulecount-1
			If $qrmodules[nrow+1][ncol+1] = true ndarkcount++ Ok 
		Next 
	Next 
	nratio = 100*ndarkcount/nmodulecount/nmodulecount-50
	If nratio < 0 nratio = -nratio Ok 
	npenalty += (nratio/5)*10
	Return npenalty 
	
# Whether a module is dark. Anything outside the grid, or never written, counts as light.
Func qr_isdark(nrow, ncol)

	If nrow < 0 Or $qrmodulecount <= nrow Or ncol < 0 Or $qrmodulecount <= ncol Return false Ok 
	If isnull($qrmodules[nrow+1][ncol+1]) Return false Ok 
	Return $qrmodules[nrow+1][ncol+1]
	
# Draws the symbol as one SVG path with a relative sub-path per module, instead of one
# rectangle per module. A QR code has hundreds of dark modules, and the single path keeps the
# file a fraction of the size.
Func qr_createsvg(ncellsize, nmargin)

	If isnull(ncellsize) ncellsize = 2 Ok 
	If isnull(nmargin) nmargin = ncellsize*4 Ok 
	nsize = $qrmodulecount*ncellsize+nmargin*2
	crect = "l"+ncellsize+",0 0,"+ncellsize+" -"+ncellsize+",0 0,-"+ncellsize+"z "
	csvg = '<svg xmlns="http://www.w3.org/2000/svg" version="1.1" width="'+nsize+'" height="'+nsize+'" viewBox="0 0 '+nsize+" "+nsize+'">'
	csvg += '<rect width="100%" height="100%" fill="white"/>'
	csvg += '<path d="'
	For nrow = 0 To $qrmodulecount-1
		nrowpx = nrow*ncellsize+nmargin 
		For ncol = 0 To $qrmodulecount-1
			If qr_isdark(nrow, ncol)
				ncolpx = ncol*ncellsize+nmargin 
				csvg += "M"+ncolpx+","+nrowpx+crect 
			Ok 
		Next 
	Next 
	csvg += '" fill="black"/></svg>'
	Return csvg 
	
# Checks the text against the mode asked for and widens the mode if it does not fit,
# recording a warning. Each mode accepts a different alphabet: Numeric digits only, AlphaNum
# the 45 characters of its table, Byte anything. Nothing is dropped in silence.
Func qr_checkandfixmode(ctext, cmode)

	# "AUTO" means the caller has left the choice open, so the mode that packs the text most
	# tightly wins and no warning is raised. A mode named explicitly is a request, and if the
	# text does not fit it the fallback below records one.
	If upper(cmode) = "AUTO"
		Return qr_smartdetect(ctext)
	Ok 
	If cmode = "Numeric"
		If Not isdigit(ctext)
			add($qrwarnings, "Warning: Text contains non-numeric characters. Switching mode automatically...")
			If qr_isvalidqralphanum(ctext)
				Return "AlphaNum"
			Else 
				Return "Byte"
			Ok 
		Ok 
	Elseif cmode = "AlphaNum"
		If Not qr_isvalidqralphanum(ctext)
			add($qrwarnings, "Warning: Text contains characters not supported by AlphaNum. Switching to Byte.")
			Return "Byte"
		Ok 
	Ok 
	Return cmode 
	
# The mode that packs the whole text most tightly: Numeric holds digits only and packs three
# of them into ten bits, AlphaNum holds the 45 characters of its table and packs two into
# eleven, Byte holds anything at eight bits each. The first one that fits gives the smallest
# symbol.
Func qr_smartdetect(ctext)

	If isdigit(ctext) Return "Numeric" Ok 
	If qr_isvalidqralphanum(ctext) Return "AlphaNum" Ok 
	Return "Byte"
	
# Whether every character of the text is in the AlphaNum alphabet.
Func qr_isvalidqralphanum(ctext)

	cvalidchars = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ $%*+-./:"
	ntextlength = len(ctext)
	For npos = 1 To ntextlength 
		If Not substr(cvalidchars, ctext[npos]) Return false Ok 
	Next 
	Return true 
	
# Draws the symbol with block characters, two per module: a terminal cell is about twice as
# tall as it is wide, and the symbol has to stay square to be scanned off the screen. The
# pixel margin is converted into whole character cells.
Func qr_createascii(ncellsize, nmargin)

	cresult = ""
	nmargincells = ceil(nmargin/ncellsize)
	ncharmargin = nmargincells*2
	ntotalwidth = ($qrmodulecount+nmargincells*2)*2
	For nmarginrow = 1 To nmargincells cresult += copy(" ", ntotalwidth)+nl Next 
	For nrow = 1 To $qrmodulecount 
		cline = copy(" ", ncharmargin)
		For ncol = 1 To $qrmodulecount 
			If $qrmodules[nrow][ncol] cline += "██" Else cline += "  " Ok 
		Next 
		cresult += cline+copy(" ", ncharmargin)+nl 
	Next 
	For nmarginrow = 1 To nmargincells cresult += copy(" ", ntotalwidth)+nl Next 
	Return cresult 
	
# The modules as text, "1 " and "0 " per module, quiet zone included: the symbol with no
# rendering, for a caller that wants to check it itself.
Func qr_creatematrix(ncellsize, nmargin)

	cresult = ""
	nmargincells = ceil(nmargin/ncellsize)
	ncharmargin = nmargincells*2
	ntotalwidth = ($qrmodulecount+nmargincells*2)*2
	For nmarginrow = 1 To nmargincells cresult += copy(" ", ntotalwidth)+nl Next 
	For nrow = 1 To $qrmodulecount 
		cline = copy(" ", ncharmargin)
		For ncol = 1 To $qrmodulecount 
			If $qrmodules[nrow][ncol] cline += "1 " Else cline += "0 " Ok 
		Next 
		cresult += cline+copy(" ", ncharmargin)+nl 
	Next 
	For nmarginrow = 1 To nmargincells cresult += copy(" ", ntotalwidth)+nl Next 
	Return cresult 
	
# Entry point. Fills in the arguments left out from the globals, settles the mode, builds the
# symbol once, then produces only the parts asked for.
Func qr_generate(ctext, cmode, cec, ncellsize, nmargin, awant)

	If isnull(ctext) ctext = $qrtext Ok 
	If isnull(cmode) cmode = $qrencodingmode Ok 
	If isnull(cec) cec = $qrerrorcorrection Ok 
	If isnull(ncellsize) ncellsize = $qrcellsize Ok 
	If isnull(nmargin) nmargin = $qrquietzone Ok 
	If isnull(awant) awant = ["svg", "ascii", "matrix", "stats", "info"] Ok 
	$qrwarnings = []
	cmode = qr_checkandfixmode(ctext, cmode)
	qr_init(0, cec)
	qr_adddata(ctext, cmode)
	qr_make()
	aresult = []
	If find(awant, "svg") aresult[:svg] = qr_createsvg(ncellsize, nmargin) Ok 
	If find(awant, "ascii") aresult[:ascii] = qr_createascii(ncellsize, nmargin) Ok 
	If find(awant, "matrix") aresult[:matrix] = qr_creatematrix(ncellsize, nmargin) Ok 
	If find(awant, "stats") aresult[:stats] = qr_buildstats(ctext, cmode, cec, ncellsize, nmargin) Ok 
	If find(awant, "info") aresult[:info] = qr_buildinfo(cmode, cec) Ok 
	Return aresult 
	
# What the generator did, as data: the mode it settled on, the version and the mask it chose,
# the side in modules, and the warnings.
Func qr_buildinfo(cmode, cec)

	ainfo = []
	ainfo[:mode] = cmode 
	ainfo[:ec] = cec 
	ainfo[:version] = $qrtypenumber 
	ainfo[:mask] = $qrbestmaskpattern 
	ainfo[:modules] = $qrmodulecount 
	ainfo[:warnings] = $qrwarnings 
	Return ainfo 
	
# The same facts as text meant to be read, plus the capacity in codewords and the share of
# dark modules. Returns the report; the command-line block is what writes it out.
Func qr_buildstats(ctext, cmode, cec, ncellsize, nmargin)

	arsblocks = qr_getrsblocks($qrtypenumber, $qrerrorcorrectionlevel)
	ndatacapacity = sumlist(map(arsblocks, func ablock { Return ablock[2]}))
	nmodulecount = $qrmodulecount 
	ntotalmodules = nmodulecount*nmodulecount 
	ndarkcount = 0
	For nrow = 1 To nmodulecount 
		For ncol = 1 To nmodulecount 
			If $qrmodules[nrow][ncol] ndarkcount++ Ok 
		Next 
	Next 
	nratio = floor(100*ndarkcount/ntotalmodules)
	cstats = "QR Code Statistics"+nl 
	cstats += "=================="+nl 
	cstats += "Input Text: "+ctext+nl 
	cstats += "Encoding Mode: "+cmode+nl 
	cstats += "Error Correction Level: "+cec+nl 
	cstats += "Version: "+$qrtypenumber+nl 
	cstats += "Mask Pattern: "+$qrbestmaskpattern+nl 
	cstats += "Module Count (per side): "+nmodulecount+nl 
	cstats += "Total Modules: "+ntotalmodules+nl 
	cstats += "Graphic Size (px): "+(nmodulecount*ncellsize+nmargin*2)+" px"+nl 
	cstats += "Cell Size: "+ncellsize+" px"+nl 
	cstats += "Margin: "+nmargin+" px"+nl 
	cstats += "Input Length: "+len(ctext)+" bytes"+nl 
	cstats += "Total Codewords (Capacity): "+ndatacapacity+nl 
	cstats += "Dark Modules: "+ndarkcount+" ("+nratio+"%)"+nl 
	Return cstats 
	