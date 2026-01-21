' ============================================================================
' Hole Positioning Calculation Program
' ============================================================================
' Company: Rosenberg Hungária Kft.
' Department: Production Programming
'
' This program performs parameterized geometric calculations
' that determine the placement Of holes On the top of the 3D model.
' The program handles two main hole groups:
'   - Top row (top placement)
'   - Second holes (top placement)
'
' Input Parameters (read-only):
'   Magassag_meret   [mm]  - Model height
'   Melyseg_meret    [mm]  - Model depth
'
' Output Parameters (written):
'   d120 [mm]    - Offset of holes depending on the top, top row (from the side)
'   d128 [count] - Number of holes in depth on the top, top row
'   d130 [mm]    - Distance between holes in depth on the top, top row
'   d131 [count] - Number of holes in depth on the top, second row
'   d133 [mm]    - Distance between holes in depth on the top, second row
'  
' Constraints / Notes:
' - Minimum value for hole count is 1
' - All calculations assume millimeter units
'
' Author: Bakos Zsolt
' Date: 2026-01-20
' Version: v2.0
' ============================================================================

Sub main()
' ============================================================================
' Main program: Calculating hole placement and setting parameters
' ============================================================================
'
' ----------------------------------------------------------------------------
' READING INPUT PARAMETERS
' ----------------------------------------------------------------------------
'	
    ' Reading and converting height to Double type
	Dim h As Double
    h = CDbl(Parameter("Magassag_meret"))
	' Reading and converting depth to Double type
	Dim d As Double
    d = CDbl(Parameter("Melyseg_meret"))
    ' ------------------------------------------------------------------------
    ' DECLARATION OF VARIABLES - For calculating main holes
	' ------------------------------------------------------------------------
	Dim d120_val As Double   ' Offset of the first hole in the second row 
	Dim d128_val As Integer  ' Number of holes in the first row (depth)
    Dim d130_val As Double	 ' Distance between holes in the first row (depth)
	Dim d131_val As Integer  ' Number of holes in the second row (depth)
	Dim d133_val As Double   ' Distance between holes in the second row (depth)
	
	' Number of holes in the first row in depth, if depth > 314 then the hole count is 1
	d128_val = HolesCountOnTopInDepthTopRow(d)
	' Distance between holes in depth in the first row
	d130_val = HolesDistanceOnTopInDepthTopRow(d, d128_val)
	' Offset of the hole in second row
	d120_val = OffsetOfFirstHoleOnTopInDepthSecondRow(d, d130_val)
	
    ' ------------------------------------------------------------------------
    ' SETTING PARAMETERS - Main and middle holes
    ' ------------------------------------------------------------------------
	Parameter("d128") = d128_val
	Parameter("d130") = d130_val
	Parameter("d120") = d120_val
	Parameter("d131") = d128_val
	Parameter("d133") = d130_val
	
End Sub

' =============================================================================
' MAIN HOLE CALCULATION FUNCTIONS
' =============================================================================
'
' -----------------------------------------------------------------------------
' HolesCountOnTopInDepthTopRow
' -----------------------------------------------------------------------------
' Purpose: Determines the number of holes in depth
' 
' Parameters:
'   depth - Depth of the model (mm)
' 
' Return value:
'   Integer - Number OF holes
' 
' Logic:
'   - If depth <= 314 the number is 1
'   - Otherwise: (depth - 7 *2) / 300
' 
' Usage: When calculating number of holes d128
' ----------------------------------------------------------------------------
Function HolesCountOnTopInDepthTopRow(ByVal depth As Double)
	Dim NumberOfHoles As Integer
	Dim Calculated As Double
	' 1 hole below 314 mm
	If depth <= 314 
		Return 1
	Else
	' Calculating number of holes and converting it to integer and adding +1
		Calculated = (depth - 7 *2) / 300
		NumberOfHoles = CInt(Math.Round(Calculated, 0, MidpointRounding.AwayFromZero)) +1
	Return NumberOfHoles
	End If
End Function

' ----------------------------------------------------------------------------
' HolesDistanceOnTopInDepthTopRow
' ----------------------------------------------------------------------------
' Goal: Determines the distance between holes
' 
' Parameters:
'   depth - The depth of the model (mm)
' 
' Return value:
'   Double - The distance between holes
' 
' Logic:
'   - Distance = (depth - 2 * 7(Offset of first and last hole)) / d128_val(Number of holes)
'   - Distance is not greater then 300mm
' 
' Usage: When calculating number of holes d130
' ----------------------------------------------------------------------------
Function HolesDistanceOnTopInDepthTopRow(ByVal depth As Double, ByVal d128_val As Integer)
	Dim Distance As Double
	' Below 314 mm the ditance is 0
	If depth <= 314 
		Return 0
	Else 
	' Else Distance = (depth - 2 * 7(Offset of first and last hole)) / d128_val(Number of holes)
		Distance = (depth - 2 * 7) / d128_val
		Return Distance
	End if
End Function

' ----------------------------------------------------------------------------
' OffsetOfFirstHoleOnTopInDepthSecondRow
' ----------------------------------------------------------------------------
' Goal: Determines the offset of the first hole in second row
' 
' Parameters:
'   depth - The depth of the model (mm)
' 
' Return value:
'   Double - offset of the first hole
' 
' Logic:
'   - If depth <= 314 then the hole is in the middle 
'   - If depth > 314 then the offset is d130_val(Distance between holes in the first row) / 2 + 7(Offset of first hole in the first row)
' 
' Usage: When calculating number of holes d120
Function OffsetOfFirstHoleOnTopInDepthSecondRow(ByVal depth As Double, ByVal d130_val As Double)
	Dim Offset As Double
	' Below 314 mm the offset is model depth/2
	If depth <= 314 
		Offset = depth / 2
	' Else Offset = Distance between holes in the first row / 2 + Offset of first hole in the first row
	Else
		Offset = d130_val / 2 + 7
	End If
	return Offset
End Function