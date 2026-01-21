' ============================================================================
' Main Program
' ============================================================================
' Company: Rosenberg Hungária Kft.
' Department: Production Programming
'
' This program runs the rules in order and updates the changed part(.ipt).
' The running order is:
'   - Size_check
'   - Holes_on_the_front_surface
'   - Holes_on_bottom
'   - Holes_on_top
'
' Input Parameters (read-only):
'   Needs no input parameters
'
' Output Parameters (written):
'   No output parameters
'
' Constraints / Notes:
' - Needs all Rules in the list
'
' Author: Bakos Zsolt
' Date: 2026-01-20
' Version: v2.0
' ============================================================================
Sub main
    ' ========================================================================
    ' Main program: Runs Rules and updates part
    ' ========================================================================
	'
    ' ------------------------------------------------------------------------
    ' Runing Rules
    ' ------------------------------------------------------------------------	
	iLogicVb.RunRule("Size_check")
	iLogicVb.RunRule("Holes_on_the_front_surface")
	ilogicVb.RunRule("Holes_on_bottom")
	ilogicVb.RunRule("Holes_on_top")

    ' ------------------------------------------------------------------------
    ' Updating Part
    ' ------------------------------------------------------------------------
	iLogicVb.UpdateWhenDone = True
End Sub