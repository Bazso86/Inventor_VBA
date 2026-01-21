' ============================================================================
' Size check Program
' ============================================================================
' Company: Rosenberg Hungária Kft.
' Department: Production Programming
'
' This program checks the size of te part, if it can it be manufactured
' The program checks two parameters:
'   - Part minimal and maximal heigth 
'   - And the minimal and maximal depth
'
' Input Parameters (read-only):
'   Magassag_meret   [mm]  - Model height
'   Melyseg_meret    [mm]  - Model depth
'
' Output Parameters (written):
'
' Constraints / Notes:
'
' Author: Bakos Zsolt
' Date: 2026-01-15
' Version: v2.0
' ============================================================================
Sub Main()
    ' ========================================================================
    ' Main program: Running checks and converting parameters
    ' ========================================================================

    ' ------------------------------------------------------------------------
    ' READING INPUT PARAMETERS
    ' ------------------------------------------------------------------------
    
    ' Reading and converting height to Double type, runing CheckedHeight and updating parameters
	Magassag_meret = CheckedHeight(CDbl(Parameter("Magassag_meret")))				
	Parameter("Magassag_meret") = Magassag_meret									
	' Reading and converting height to Double type, runing CheckedHeight and updating parameters
	Melyseg_meret = CheckedDepth(CDbl(Parameter("Melyseg_meret")))					
	Parameter("Melyseg_meret") = Melyseg_meret

End Sub
' ============================================================================
' MAIN HOLE CALCULATION FUNCTIONS
' ============================================================================

' -----------------------------------------------------------------------------
' CheckedHeight
' -----------------------------------------------------------------------------
' Purpose: Checks the height of the model and verifies that it can be manufactured.
' 
' Parameters:
'   Magassag_meret - Height of the model (mm)
' 
' Return value:
'   Double - height (mm)
' 
' Logic:
'   - If height < 30 mm: Show messagebox: "It cannot be bent in this form below 30 mm!",  
'     and returns height to 30 mm
'   - Else If height > 1400: Show messagebox:"The height of the sheet is too large; there is no sheet '  '     that large!" and returns height to 1400 mm
' 
' Usage: Checking the model size if it's to big or to small for manufacturing
' ----------------------------------------------------------------------------
Function CheckedHeight(ByVal height As Double) As Double							
	If height < 30		
		' Below 30 mm, the massegebox pops up and returns the height to 30 mm. 	
		MessageBox.Show("30mm alatt nem lehet meghajtani ebben a formában!")		
		Return 30																	
	Else If height > 1400
		' Above 1400 mm, the massegebox pops up and returns the height to 1400 mm.
		MessageBox.Show("Túl nagy a lemez magassági mérete nincs ekkora lemez!")
		Return 1400																	
	End If
	Return height																	
End Function

' -----------------------------------------------------------------------------
' CheckedDepth
' -----------------------------------------------------------------------------
' Purpose: Checks the depth of the model and verifies 
' that it can be manufactured.
' 
' Parameters:
'   Melyseg_meret - Depth of the model (mm)
' 
' Return value:
'   Double - depth (mm)
' 
' Logic:
'   -If depth < 100 mm: Show messagebox: "The depth of the plate is too small, 
'    a custom-made part Is required!", and returns depth to 100 mm
'   -Else If depth > 2960 mm: Show messagebox: "The depth of the sheet is too large, 
'   there are no sheets this large!", and returns depth to 2960 mm
' 
' Usage: Checking the model size if it's to big for manufacturing
' ----------------------------------------------------------------------------
Function CheckedDepth(ByVal depth As Double) As Double
	If depth < 300
		' Below 300 mm, the massegebox pops up and returns the depth to 300 mm. 
		MessageBox.Show("Túl kicsi a lemez mélyégi mérete, egyedi alkatréz terezése szükséges!")
		Return 300
	Else If depth > 2920
		' Above 2920 mm, the massegebox pops up and returns the depth to 2920 mm.
		MessageBox.Show("Túl nagy a lemez mélyégi mérete nincs ekkora lemez!")
		Return 2920																	
	End If
	Return depth																	
End Function