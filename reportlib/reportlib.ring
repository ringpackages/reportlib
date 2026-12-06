/*
**	Project : Ring Report Designer
**	File    : reportlib/reportlib.ring
**	Purpose : Load this file to use the report engine in any Ring application
**
**		load "reportdesigner/reportlib/reportlib.ring"
*/

load "guilib.ring"

# The order is important (constants, then functions, then classes)
load "constants.ring"
load "utils.ring"
load "formatter.ring"
load "expression.ring"
load "dataset.ring"
load "template.ring"
load "fonts.ring"
load "richtext.ring"
load "thirdparty/ringqr/ringqr.ring"
load "thirdparty/ringbc/ringbc.ring"
load "barcode.ring"
load "chart.ring"
load "crosstab.ring"
load "generator.ring"
load "chartpainter.ring"
load "crosstabpainter.ring"
load "renderer.ring"
load "htmlexport.ring"
load "icons.ring"
load "report.ring"
load "previewwindow.ring"
