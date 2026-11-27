within DataCenterMG.ComponentInventory.Generation.Examples.Data;
record FBMData "IEEE FBM data (Tables II, III, VI and Fig. 1), pu on 892.4 MVA"
  extends Modelica.Icons.Record;
  parameter Real M_b=892.4e6 "Navajo unit rating, VA";
  parameter Real Po=0.9 "Generator output, pu (case 1-T)";
  parameter Real PF=0.9 "Power factor, lagging (case 1-T)";
  parameter Real Xd=1.79, Xq=1.71, Xpd=0.169, Xpq=0.228,
    Xppd=0.135, Xppq=0.200, Xl=0.13 "Table II reactances, pu";
  parameter Real Tpd0=4.3, Tppd0=0.032, Tpq0=0.85, Tppq0=0.05 "Table II time constants, s";
  parameter Real Hturb[4]={0.092897,0.155589,0.858670,0.884215} "HP, IP, LPA, LPB inertia, s";
  parameter Real Hgen=0.868495 "Generator inertia, s";
  parameter Real Hexc=0.0342165 "Exciter inertia, s";
  parameter Real Kturb[4]={19.303,34.929,52.038,70.858} "HP-IP, IP-LPA, LPA-LPB, LPB-GEN, pu torque/rad";
  parameter Real Kexc=2.822 "GEN-EXC, pu torque/rad";
  parameter Real F[4]={0.30,0.26,0.22,0.22} "Steady-state torque split HP, IP, LPA, LPB";
  parameter Real XT=0.14 "Step-up transformer, pu";
  parameter Real RL=0.02 "Line resistance, pu";
  parameter Real XL=0.50 "Line reactance, pu";
  parameter Real XC=0.371 "Series capacitor, case 1-T, pu";
  parameter Real XSYS=0.06 "System reactance, pu";
  parameter Real XF=0.04 "Fault reactance at bus B, pu";
  parameter Real tFault=0.075 "Fault duration, s";
  annotation (Documentation(info="<html>
<p>IEEE Subsynchronous Resonance Task Force, &quot;First benchmark model for computer simulation of subsynchronous resonance&quot;, IEEE Trans. PAS-96(5), 1977.</p>
<p>Shaft data are per unit on the machine base; the spring constant base is base torque per electrical radian.</p>
<table cellspacing=\"0\" cellpadding=\"2\" border=\"1\" width=\"100%\"><tr>
<td><h4>Item</h4></td>
<td><h4>Value (pu on 892.4 MVA)</h4></td>
<td><h4>What it is</h4></td>
</tr>
<tr>
<td><p>Transformer XT</p></td>
<td><p>j0.14</p></td>
<td><p>Step-up transformer at the plant</p></td>
</tr>
<tr>
<td><p>Line</p></td>
<td><p>0.02 + j0.50</p></td>
<td><p>Long transmission line</p></td>
</tr>
<tr>
<td><p>Series capacitor Xc</p></td>
<td><p>&minus;j0.371</p></td>
<td><p>Cancels part of the line reactance (case 1-T)</p></td>
</tr>
<tr>
<td><p>System Xsys</p></td>
<td><p>j0.06</p></td>
<td><p>The rest of the grid, ending in an infinite bus</p></td>
</tr>
<tr>
<td><p>Operating point</p></td>
<td><p>P = 0.9, Q = 0.436</p></td>
<td><p>Power factor 0.9 lagging</p></td>
</tr>
<tr>
<td><p>Fault</p></td>
<td><p>jXF = 0.04 at bus B, 1.000 to 1.075 s</p></td>
<td><p>Three-phase fault, 75 ms</p></td>
</tr>
</table>
</html>"));
end FBMData;
