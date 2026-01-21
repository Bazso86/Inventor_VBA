' ============================================================================
' Size check Program
' ============================================================================
' Company: Rosenberg Hungária Kft.
' Department: Production Programming
'
' This program performs parameterized geometric calculations
' that determine the placement Of holes on the bottom of the model.
'   - Holes on the bottom of the model (lower placement)
'
' Input Parameters (read-only):
'   Magassag_meret   [mm]  - Model height
'   Melyseg_meret    [mm]  - Model depth
'
' Output Parameters (written):
'   d75 [mm]    - Number of holes at the bottom	
'	d77 [mm]    - Distance between holes at the bottom
'
' Constraints / Notes:
'
' Author: Bakos Zsolt
' Date: 2026-01-19
' Version: v2.0
' ============================================================================
Sub Main
' ============================================================================
' Main program: Calculating hole placement and setting parameters
' ============================================================================
'
' ----------------------------------------------------------------------------
' READING INPUT PARAMETERS
' ----------------------------------------------------------------------------
' Reading and converting depth to Double type
d = CDbl(Parameter("Melyseg_meret"))

' ----------------------------------------------------------------------------
' DECLARATION OF VARIABLES - For calculating holes on bottom
' ----------------------------------------------------------------------------
Dim d75_val As Integer
Dim d77_val As Double

' ----------------------------------------------------------------------------
' CALCULATION OF MAIN HOLES
' ----------------------------------------------------------------------------
' Number of holes at the bottom of the model
d75_val = HolesCountInDepthOnBottom(d)
' Distance between center holes at the bottom on the model 
d77_val = DistanceBetweenHolesInDepthOnBottom(d, d75_val)

' ----------------------------------------------------------------------------
' SETTING PARAMETERS - For holes on the bottom
' ----------------------------------------------------------------------------
Parameter("d75") = d75_val
Parameter("d77") = d77_val	
	
End Sub

' ============================================================================
' HOLE CALCULATION FUNCTIONS
' ============================================================================
'
' -----------------------------------------------------------------------------
' HolesCountInDepthOnBottom
' -----------------------------------------------------------------------------
' Purpose: Determines number of holes in depth
' 
' Parameters:
'   depth - Depth of the model (mm)
' 
' Return value:
'   Integer - number of holes (min 1)
' 
' Logic:
'   - Number of holes is calculated as depth - 2 * 85(first and last hole from the sides) / 300(maximum distance between holes)
'   - Number of holes rounded and converted to integer
' 
' Usage: When calculating number of holes (d75)
' ----------------------------------------------------------------------------
Function HolesCountInDepthOnBottom(ByVal depth As Double) As Integer
	Dim Calculated As Double
	Dim NumberOfHoles As Integer
	Calculated = (depth - 85 *2) / 300
	NumberOfHoles = CInt(Math.Round(Calculated, 0, MidpointRounding.AwayFromZero)) +1
	Return NumberOfHoles
End Function

' -----------------------------------------------------------------------------
' DistanceBetweenHolesInDepthOnBottom
' -----------------------------------------------------------------------------
' Purpose: Determines the distance between holes
' 
' Parameters:
'   depth - Depth of the model (mm)
' 
' Return value:
'   Double - distance between holes (mm)
' 
' Logic:
'   - distance between holes - 2 * 85(first and last hole from the sides) / d75_val(number of holes)
' 
' Usage: When calculating distance between holes (d77)
' --------------------------------------------------
Function DistanceBetweenHolesInDepthOnBottom(ByVal depth As Double, ByVal d75_val As Integer) As Double
	Return (depth - 85 * 2) / d75_val
End Function