' ============================================================================
' Hole Positioning Calculation Program
' ============================================================================
' Company: Rosenberg Hungária Kft.
' Department: Production Programming
'
' This program performs parameterized geometric calculations
' that determine the placement Of holes In a 3D model.
' The program handles three main hole groups:
'   - Main holes (frontal placement)
'   - Central holes (internal placement)
'   - Side holes (side placement)

' Input Parameters (read-only):
'   Magassag_meret   [mm]  - Model height
'   Melyseg_meret    [mm]  - Model depth
'   d32              [mm]  - End hole distance from edge
'
' Output Parameters (written):
'   d31  [mm]    - Offset of holes depending On the bottom (height)
'   d40  [count] - Number of holes in depth direction (MIN = 1)
'   d42  [mm]    - Distance between holes in depth direction
'   d46  [count] - Number of holes in height direction
'   d48  [mm]    - Hole offset in height direction
'   d49  [mm]    - Number of first middle holes in height
'   d51  [mm]    - Distance between center holes in height 
'   d52  [count] - Number of second center holes in height
'   d54	 [mm]    - Distance between center holes in depth
'   d88  [mm]    - Offset of side holes from the bottom
'   d97  [count] - Number of side holes
'   d99  [mm]    - Distance between side holes
'
' Constraints / Notes:
' - d40 must never be 0 (Inventor will fail)
' - Minimum value for hole count is 1
' - All calculations assume millimeter units
'
' Author: Bakos Zsolt
' Date: 2026-01-15
' Version: v2.0
' ============================================================================

Sub Main()
    ' ========================================================================
    ' Main program: Calculating hole placement and setting parameters
    ' ========================================================================

    ' ------------------------------------------------------------------------
    ' READING INPUT PARAMETERS
    ' ------------------------------------------------------------------------
    
    ' Reading and converting height to Double type
    Dim h As Double
    h = CDbl(Parameter("Magassag_meret"))
    
    ' Reading and converting depth to Double type
    Dim d As Double
    d = CDbl(Parameter("Melyseg_meret"))
    
    ' Bottom hole from the edge (EndHoleFromEdge)
    Dim EndHoleFromEdge As Double
    EndHoleFromEdge = CDbl(Parameter("d32"))
    
    ' ------------------------------------------------------------------------
    ' DECLARATION OF VARIABLES - For calculating main holes
    ' ------------------------------------------------------------------------
    Dim d31_val As Double  ' Offset holes depending on the bottom (height)
    Dim d40_val As Double  ' Number of holes in depth
    Dim d42_val As Double  ' Distance between holes in depth
    Dim d46_val As Integer ' Number of holes in height
    Dim d48_val As Double  ' Offset holes in height
    
    ' ------------------------------------------------------------------------
    ' DECLARATION OF VARIABLES - Calculation of center holes
    ' ------------------------------------------------------------------------
    Dim d49_val As Integer ' Number of first middle holes in height
    Dim d51_val As Double  ' Distance between center holes in height 
    Dim d52_val As Integer ' Number of second center holes in height
    Dim d54_val As Double  ' Distance between center holes in depth
    
    ' ------------------------------------------------------------------------
    ' CALCULATION OF MAIN HOLES
    ' ------------------------------------------------------------------------
    
    ' Offset holes depending on the bottom (height)
    ' If height < 80 mm: hole is in the middle, otherwise 25 mm from the bottom
    d31_val = HolesOffsetInHeightFromTheBottom(h)
    
    ' Number of holes in depth (one hole per 300 mm, rounded up)
    d40_val = HolesCountInDepth(d)
    
    ' Distance between holes in depth
    ' Takes into account the offset of the outer holes
    d42_val = DistanceBetweenHolesInDepth(d, d40_val, EndHoleFromEdge)
    
	' Number of holes in height
    ' If height < 80 mm: 1 hole, otherwise 2 holes
    d46_val = HolesCountInHeight(h)
    
    ' Offset holes in height
    ' If height < 80 mm: hole is in the middle, otherwise 25 mm from the top
    d48_val = HolesOffsetInHeight(h)
    
    ' ------------------------------------------------------------------------
    ' CALCULATING MIDDLE HOLES
    ' ------------------------------------------------------------------------
    
    ' Number of holes in the first middle row in height
    ' If height <= 350 mm: 1 hole, otherwise calculated value
    d49_val = FirstMiddleHolesCountInHeight(h)
    
    ' Distance between center holes in height
    ' If height <= 350 mm: 0 (no center hole)
    d51_val = DistanceBetweenMiddleHolesInHeight(h, d49_val)
    
    ' Number of second center holes in height
    ' If height <= 350 mm: 1 hole, otherwise 2 holes
    d52_val = SecondMiddleHolesCountInHeight(h)
    
    ' Distance between center holes in depth
    ' If height <= 350 mm: 0, otherwise total depth minus edges
    d54_val = DistanceBetweenMiddleHolesInDepth(d, h, EndHoleFromEdge)
    
    ' ------------------------------------------------------------------------
    ' SETTING PARAMETERS - Main and middle holes
    ' ------------------------------------------------------------------------
    Parameter("d31") = d31_val
    Parameter("d40") = d40_val
    Parameter("d42") = d42_val
    Parameter("d46") = d46_val
    Parameter("d48") = d48_val
    Parameter("d49") = d49_val
    Parameter("d51") = d51_val
    Parameter("d52") = d52_val
    Parameter("d54") = d54_val
    
    ' ------------------------------------------------------------------------
    ' CALCULATION OF SIDE HOLES
    ' ------------------------------------------------------------------------
    Dim d88_val As Double  ' Offset of side holes from the bottom
    Dim d97_val As Integer ' Number of side holes
    Dim d99_val As Double  ' Distance between side holes
    
    ' Offset side holes from the bottom (same as for the main holes)
    d88_val = FirstSideHole(h)
    
    ' Number of side holes
    ' If height <= 160 mm: 1 hole
    ' If 160 < height <= 350 mm: 2 holes
    ' Otherwise: calculated value
    d97_val = SideHoleCount(h)
    
    ' Distance between holes on the side
    d99_val = SideHoleDistance(h, d97_val)
    
    ' ------------------------------------------------------------------------
    ' SETTING PARAMETERS - Side holes
    ' ------------------------------------------------------------------------
    Parameter("d88") = d88_val
    Parameter("d97") = d97_val
    Parameter("d99") = d99_val
    
End Sub

' ============================================================================
' MAIN HOLE CALCULATION FUNCTIONS
' ============================================================================

' --------------------------------------------------------- -------------------
' HolesOffsetInHeightFromTheBottom
' ----------------------------------------------------------------- -----------
' Purpose: Determines the offset of holes relative to the bottom
' 
' Parameters:
'   height - Height of the model (mm)
' 
' Return value:
'   Double - Offset value (mm)
' 
' Logic:
'   - If height < 80 mm: The hole is in the middle of the height (height / 2)
'   - Otherwise: Fixed 25 mm offset from the bottom
' 
' Usage: When calculating main holes (d31) and side holes (d88)
' ----------------------------------------------------------------------------
Function HolesOffsetInHeightFromTheBottom(ByVal height As Double)
    If height < 80 Then
        ' At low heights, the hole is centered.
        Return height / 2
    Else
        ' At greater heights, a fixed 25 mm offset from the bottom
        Return 25
    End If
End Function

' ----------------------------------------------------------------------------
' HolesCountInHeight
' ----------------------------------------------------------------------------
' Goal: Determine the number of holes in height
' 
' Parameters:
'   height - The height of the model (mm)
' 
' Return value:
'   Integer - The number of holes (1 or 2)
' 
' Logic:
'   - If height < 80 mm: 1 hole
'   - Otherwise: 2 holes
' 
' Output parameter: d46
' ----------------------------------------------------------------------------
Function HolesCountInHeight(ByVal height As Double) As Integer
    If height < 80 Then
        Return 1
    Else
        Return 2
    End If
End Function

' ----------------------------------------------------------------------------
' HolesOffsetInHeight
' ----------------------------------------------------------------------------
' Purpose: Determines the offset of holes in height
' 
' Parameters:
'   height - Height of the model (mm)
' 
' Return value:
'   Double - Offset value (mm)
' 
' Logic:
'   - If height < 80 mm: The hole is in the middle of the height (height / 2)
'   - Otherwise: 50 mm from the top (height - 50)
' 
' Output parameter: d48
' ----------------------------------------------------------------------------
Function HolesOffsetInHeight(ByVal height As Double) As Double
    If height < 80 Then
        ' At low heights, the hole is centered.
        Return height / 2
    Else
        ' At greater heights, 25 mm from the top and 25 mm from the bottom
        Return height - 50
    End If
End Function

' ----------------------------------------------------------------------------
' HolesCountInDepth
' ----------------------------------------------------------------------------
' Goal: Determine the number of holes in depth
' 
' Parameters:
'   depth - The depth of the model (mm)
' 
' Return value:
'   Double - The number of holes (rounded up)
' 
' Logic:
'   - Calculates: depth / 300 (one hole per 300 mm)
'   - Rounds up (using the AwayFromZero method)
'   - Minimum of 1 hole guaranteed
' 
' Output parameter: d40
' ----------------------------------------------------------------------------
Function HolesCountInDepth(ByVal depth As Double) As Double
    Dim Calculated As Double
    Dim NumberOfHoles As Integer
    
	If depth <= 300
		NumberOfHoles = 2 
	Else
    ' Calculation: depth divided by 300 mm
    	Calculated = depth / 300

    ' Round up (towards values further away from 0)
    	NumberOfHoles = CInt(Math.Round(Calculated, 0, MidpointRounding.AwayFromZero))
    End If   
    Return NumberOfHoles
End Function

' ----------------------------------------------------------------------------
' DistanceBetweenHolesInDepth
' ----------------------------------------------------------------------------
' Goal: Determine the distance between holes in depth
' 
' Parameters:
'   depth - The depth of the model (mm)
'   d40_val - The number of holes in depth
'   EndHoleFromEdge - The distance of the outer hole from the edge (mm)
' 
' Return value:
'   Double - The distance between holes (mm)
' 
' Logic:
'   - If d40_val < 1, sets it to 1 (minimum 1 hole)
'   - Calculates: (depth - 2 * EndHoleFromEdge) / (d40_val - 1)
'   - Takes into account the offset of the edge holes
' 
' Output parameter: d42
' ----------------------------------------------------------------------------
Function DistanceBetweenHolesInDepth(ByVal depth As Double, ByVal d40_val As Integer, ByVal EndHoleFromEdge As Double) As Double
    Dim Distance As Double
	' Distance for base calculation
    Distance = depth - 2*EndHoleFromEdge
    ' Guarantee of at least 1 hole
    If d40_val < 1 Then d40_val = 1
	If d40_val = 1
	'Returns base calculation
		Return Distance
	Else
    	' Distance calculation: (total depth - 2 * edge case offset) / (number of holes - 1)
    	Return Distance / (d40_val -1)
    End If
End Function

' ============================================================================
' CALCULATION FUNCTIONS FOR CENTER HOLES
' ============================================================================

' ----------------------------------------------------------------------------
' FirstMiddleHolesCountInHeight
' ----------------------------------------------------------------------------
' Goal: Determine the number of holes in the first middle row in height
' 
' Parameters:
'   height - Model height (mm)
' 
' Return value:
'   Double - Number of holes
' 
' Logic:
'   - If height <= 350 mm: 1 hole
'   - Otherwise: ((height - 50) / 300) + 1 (rounded up)
' 
' Output parameter: d49
' ----------------------------------------------------------------------------
Function FirstMiddleHolesCountInHeight(ByVal height As Double) As Double
    Dim NumberOfHoles As Integer
    Dim Calculated As Double
    
    If height <= 350 Then
        ' Only 1 hole in center at height lower or equal to 350
        NumberOfHoles = 1
        Return NumberOfHoles
    Else
        ' Value calculated at higher than 350: (altitude - 50) / 300 + 1
        Calculated = (height - 50) / 300
        NumberOfHoles = CInt(Math.Round(Calculated, 0, MidpointRounding.AwayFromZero)) + 1
        Return NumberOfHoles
    End If
End Function

' ----------------------------------------------------------------------------
' SecondMiddleHolesCountInHeight
' ----------------------------------------------------------------------------
' Goal: Determine the number of holes in the second middle row in terms of height
' 
' Parameters:
'   height - The height of the model (mm)
' 
' Return value:
'   Integer - The number of holes (1 or 2)
' 
' Logic:
'   - If height <= 350 mm: 1 hole
'   - Otherwise: 2 holes
' 
' Output parameter: d52
' ----------------------------------------------------------------------------
Function SecondMiddleHolesCountInHeight(ByVal height As Double) As Integer
    If height <= 350 Then
        Return 1
    Else
        Return 2
    End If
End Function

' ----------------------------------------------------------------------------
' DistanceBetweenMiddleHolesInDepth
' ----------------------------------------------------------------------------
' Purpose: Determines the distance between the center holes in depth
' 
' Parameters:
'   depth - The depth of the model (mm)
'   height - The height of the model (mm)
'   EndHoleFromEdge - Distance of the outer hole from the edge (mm)
' 
' Return value:
'   Double - The distance (mm), or 0 if there is no center hole
' 
' Logic:
'   - If height <= 350 mm: 0 (no center hole)
'   - Otherwise: depth - (2 * EndHoleFromEdge) (total depth minus the edges)
' 
' Output parameter: d54
' ----------------------------------------------------------------------------
Function DistanceBetweenMiddleHolesInDepth(ByVal depth As Double, ByVal height As Double, ByVal EndHoleFromEdge As Double)
    If height <= 350 Then
        ' No middle hole under 350 mm
        Return 0
    Else
        ' Over 350 mm full depth minus the edges
        Return depth - (2 * EndHoleFromEdge)
    End If
End Function

' ----------------------------------------------------------------------------
' DistanceBetweenMiddleHolesInHeight
' ----------------------------------------------------------------------------
' Purpose: Determines the distance between the center holes in height
' 
' Parameters:
'   height - The height of the model (mm)
'   d49_val - The number of front center holes
' 
' Return value:
'   Double - The distance (mm), or 0 if there are no center holes
' 
' Logic:
'   - If height <= 350 mm: 0 (no center holes)
'   - Otherwise: (height - 50) / d49_val
' 
' Output parameter: d51
' ----------------------------------------------------------------------------
Function DistanceBetweenMiddleHolesInHeight(ByVal height As Double, ByVal d49_val As Integer)
    If height <= 350 Then
        ' No middle hole under 350 mm
        Return 0
    Else
        ' Even distribution over 350 mm
        Return (height - 50) / d49_val
    End If
End Function

' ============================================================================
' CALCULATION FUNCTIONS FOR SIDE HOLES
' ============================================================================

' ----------------------------------------------------------------------------
' FirstSideHole
' ----------------------------------------------------------------------------
' Goal: Determine the offset of the first side hole from the bottom
' 
' Parameters:
'   height - Model height (mm)
' 
' Return value:
'   Double - Offset value (mm)
' 
' Logic:
'   - If height <= 160 mm: The hole is in the middle of the height (height / 2)
'   - Otherwise: Fixed 25 mm offset from the bottom
' ----------------------------------------------------------------------------
Function FirstSideHole(ByVal height As Double)
    If height <= 160 Then
        ' Only 1 hole in center at height lower or equal to 350
        Return height / 2
    Else
        ' Over 160 height, a fixed 25 mm offset from the bottom
        Return 25
    End If
End Function

' ----------------------------------------------------------------------------
' SideHoleCount
' ----------------------------------------------------------------------------
' Goal: Determine the number of side holes
' 
' Parameters:
'   height - Model height (mm)
' 
' Return value:
'   Integer - Number of holes
' 
' Logic:
'   - If height <= 160 mm: 1 hole
'   - If 160 < height <= 350 mm: 2 holes
'   - Otherwise: ((height - 50) / 300) + 1 (rounded up)
' 
' Output parameter: d97
' ----------------------------------------------------------------------------
Function SideHoleCount(ByVal height As Double)
    Dim NumberOfHoles As Integer
    Dim Calculated As Double
    
    If height <= 160 Then
        ' 1 hole below 160mm height
        NumberOfHoles = 1
    Else
        ' Value calculated at a height greater than 350 mm
        Calculated = (height - 50) / 300
        NumberOfHoles = CInt(Math.Round(Calculated, 0, MidpointRounding.AwayFromZero)) + 1
    End If
    
    ' Return value 
    Return NumberOfHoles
End Function

' ----------------------------------------------------------------------------
' SideHoleDistance
' ----------------------------------------------------------------------------
' Purpose: Determines the distance between the side holes
' 
' Parameters:
'   height - The height of the model (mm)
'   d97_val - The number of side holes
' 
' Return value:
'   Double - The distance (mm)
' 
' Logic:
'   - If height <= 160 mm: 0 (no distance, because there is only 1 hole)
'   - If 160 < height <= 350 mm: height - 50 (fixed distance)
'   - Otherwise: (height - 50) / d97_val (calculated distance based on the number of holes)
' 
' Output parameter: d99
' ----------------------------------------------------------------------------
Function SideHoleDistance(ByVal height As Double, ByVal d97_val As Integer)
	Dim Distance As Double
    If height <= 160 Then
        ' 1 hole below 160mm height, there is no distance
        Return 0
    Else If height > 160 And height <= 350 Then
        ' Közepes magasságnál fix távolság: magasság - 50 mm
		Distance = height - 50
        Return Distance
    Else If height < 350
        ' Fixed distance between 160 mm and 350 mm: Height - 2*25 (25 mm is the distance between the bottom and top holes from the edge)
        ' This ensures even distribution.
		Distance = (height - 50) / d97_val
        Return Distance
    End If
End Function