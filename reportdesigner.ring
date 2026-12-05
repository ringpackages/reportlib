/*
**	Project : Ring Report Designer
**	File    : reportdesigner.ring
**	Purpose : Start the report designer
**
**	Run (from this folder) : ring reportdesigner.ring [report.rrpt]
*/

load "guilib.ring"
load "reportlib/reportlib.ring"

load "designer/dutils.ring"
load "designer/dschema.ring"
load "designer/dstate.ring"
load "designer/dcanvas.ring"
load "designer/dprops.ring"
load "designer/dactions.ring"
load "designer/ddialogs.ring"
load "designer/dwindow.ring"

new qApp {
	styleFusion()
	openWindow(:ReportDesignerController)
	exec()
}
