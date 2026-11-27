within DataCenterMG.ComponentInventory.Generation.GenUnit.BaseClasses;
partial model PartialGeneratorRotor
  "Interface of the generator rotor: two shaft ends (turbine side, exciter side), electrical torque in, speed and angle out"
  import SI = Modelica.Units.SI;
  outer OpenIPSL.Electrical.SystemBase SysData;
  parameter OpenIPSL.Types.ApparentPower M_b "Machine base power, same as the generator's M_b";
  parameter Real pole_no = 2 "Number of poles";
  parameter OpenIPSL.Types.Time H "Generator rotor inertia constant on M_b, s";
  parameter Real D = 0 "Speed damping, pu (same meaning as the OpenIPSL machine D)";
  parameter Boolean steadyStateInit = true
    "Start at synchronous speed (SPEED = 0) and at the machine's angle ANGLE0. Set false if a test fixes speed or angle from outside"
    annotation (Evaluate=true, choices(checkBox=true), Dialog(group="Initialization"));
  final parameter SI.AngularVelocity wm = 2*Modelica.Constants.pi*SysData.fn*2/pole_no "Mechanical base (synchronous) speed";
  final parameter SI.Torque Tb = M_b/wm "Base torque";
  final parameter SI.Inertia J = 2*H*M_b/wm^2 "Total rotor inertia";

  Modelica.Mechanics.Rotational.Interfaces.Flange_a flange_a "Turbine side of the generator rotor"
    annotation (Placement(transformation(extent={{-110,-10},{-90,10}})));
  Modelica.Mechanics.Rotational.Interfaces.Flange_b flange_b "Exciter side of the generator rotor"
    annotation (Placement(transformation(extent={{90,-10},{110,10}})));
  Modelica.Blocks.Interfaces.RealInput TELEC "Electrical (air-gap) torque Te, pu on M_b (from GENDCOTorqueCoupling.TELEC)"
    annotation (Placement(transformation(extent={{-20,-20},{20,20}}, rotation=90, origin={-40,-120})));
  Modelica.Blocks.Interfaces.RealInput ANGLE0 "Initial rotor angle, electrical rad (from GENDCOTorqueCoupling.ANGLE0)"
    annotation (Placement(transformation(extent={{-20,-20},{20,20}}, rotation=90, origin={40,-120})));
  Modelica.Blocks.Interfaces.RealOutput SPEED "Rotor speed deviation, pu (to the machine and the governor)"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}}, rotation=90, origin={-40,110})));
  Modelica.Blocks.Interfaces.RealOutput ANGLE "Rotor angle, electrical rad (to the machine)"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}}, rotation=90, origin={40,110})));
  Modelica.Blocks.Interfaces.RealOutput T_gen "Torque inside the rotor body, pu (0 for the one-inertia rotor)"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}}, rotation=90, origin={80,110})));
  Modelica.Blocks.Interfaces.RealOutput PHI[2] "Angle of the turbine-side and exciter-side end of the rotor, electrical rad"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}}, rotation=90, origin={0,110})));
protected
  Real Tdamp "Speed-damping torque, pu (OpenIPSL form D*w/(1+w))";
equation
  Tdamp = D*SPEED/(1 + SPEED);
  annotation (Icon(graphics={Rectangle(extent={{-100,100},{100,-100}}, lineColor={0,0,0}, fillColor={255,255,255}, fillPattern=FillPattern.Solid),
        Line(points={{-100,0},{-50,0}}), Line(points={{50,0},{100,0}}),
        Text(extent={{-100,-60},{-20,-90}}, textString="Te"),
        Text(extent={{-150,150},{150,120}}, textString="%name", textColor={0,0,255})}),
    Documentation(info="<html>
<p>Common interface of <code>GeneratorRotor</code> (one inertia) and <code>GeneratorRotorSplit</code> (two halves joined by a spring), so <code>MultiMassShaftMechInterface</code> can use either one.</p>
<p><b>Reference frame.</b> All flange angles and speeds are deviations from the synchronous frame: flange.w = 0 means the rotor turns at synchronous speed (2&pi;f&middot;2/p rad/s). A test that holds a flange at synchronous speed must therefore use a speed of <b>0</b>, not 2&pi;f.</p>
<p><b>Torques.</b> Flange torques are in N&middot;m (Modelica sign convention: torque into the rotor through a flange accelerates it). TELEC is in pu on M_b and is converted inside with Tb = M_b/&omega;m.</p></html>"));
end PartialGeneratorRotor;
