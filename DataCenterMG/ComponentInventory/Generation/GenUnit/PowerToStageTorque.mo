within DataCenterMG.ComponentInventory.Generation.GenUnit;
block PowerToStageTorque
  "GGOV1 PMECH (pu) to per-mass turbine torques (N.m) with a fixed split (constant-torque turbine, as in the FBM)"
  import SI = Modelica.Units.SI;
  outer OpenIPSL.Electrical.SystemBase SysData;
  parameter Integer N = 4;
  parameter Real F[N] "Torque fractions, sum = 1";
  parameter OpenIPSL.Types.ApparentPower M_b;
  parameter Real pole_no = 2;
  final parameter SI.Torque Tb = M_b/(2*Modelica.Constants.pi*SysData.fn*2/pole_no);
  Modelica.Blocks.Interfaces.RealInput PMECH "Turbine output, pu on M_b (torque = power at rated speed)"
    annotation (Placement(transformation(extent={{-140,-20},{-100,20}})));
  Modelica.Blocks.Interfaces.RealOutput tau[N] "Torque per mass, N.m"
    annotation (Placement(transformation(extent={{100,-10},{120,10}})));
equation
  // Torque is not divided by the generator speed: feeding generator speed back onto the
  // turbine masses is non-collocated and gives the torsional modes negative damping.
  tau = F*PMECH*Tb;
  annotation (Icon(graphics={Rectangle(extent={{-100,100},{100,-100}}, lineColor={0,0,127}, fillColor={255,255,255}, fillPattern=FillPattern.Solid),
        Text(extent={{-60,20},{60,-60}},
          textString="P 
-> 
tau[%N]", textColor={0,0,0}),                                        Text(extent={{-150,90},
              {150,50}},                                                                                 textString="%name", textColor={0,0,255})}),
      Documentation(info="<html>
<p>Splits the governor&rsquo;s PMECH into torque on each turbine mass (For example, 30/26/22/22 &percnt;).</p>
</html>"));
end PowerToStageTorque;
