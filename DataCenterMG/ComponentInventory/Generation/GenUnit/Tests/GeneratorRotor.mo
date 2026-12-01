within DataCenterMG.ComponentInventory.Generation.GenUnit.Tests;
package GeneratorRotor
  "Generator rotor on its own (no machine, no network): swing equation, sign convention, one inertia vs split rotor"
  extends Modelica.Icons.ExamplesPackage;

  model TorqueStep
    "One-inertia rotor: turbine torque = Te (nothing moves), then +0.1 pu turbine torque at t = 1 s"
    extends Modelica.Icons.Example;
    parameter Real H = 1.5 "Rotor inertia constant, s";
    parameter Real Te = 0.9 "Electrical torque, pu";
    parameter Real dT = 0.1 "Turbine torque step, pu";
    inner OpenIPSL.Electrical.SystemBase SysData(S_b=100e6, fn=60)
      annotation (Placement(transformation(extent={{-100,80},{-60,100}})));
    DataCenterMG.ComponentInventory.Generation.GenUnit.GeneratorRotor rotor(M_b=100e6, H=H, D=0)
      annotation (Placement(transformation(extent={{0,-20},{40,20}})));
    Modelica.Blocks.Sources.Step turbinePu(height=dT, offset=Te, startTime=1) "Turbine torque, pu"
      annotation (Placement(transformation(extent={{-100,-10},{-80,10}})));
    Modelica.Blocks.Math.Gain toNm(k=rotor.Tb) "pu -> N.m"
      annotation (Placement(transformation(extent={{-70,-10},{-50,10}})));
    Modelica.Mechanics.Rotational.Sources.Torque turbine(useSupport=false)
      annotation (Placement(transformation(extent={{-40,-10},{-20,10}})));
    Modelica.Blocks.Sources.Constant electricalPu(k=Te) "Electrical torque, pu"
      annotation (Placement(transformation(extent={{-60,-60},{-40,-40}})));
    Modelica.Blocks.Sources.Constant angle0(k=0)
      annotation (Placement(transformation(extent={{80,-60},{60,-40}})));
    Real SPEED_expected "Analytic speed: dT/(2H)*(t - 1) after the step";
    Real error "rotor.SPEED - SPEED_expected (must stay ~0)";
  equation
    SPEED_expected = if time < 1 then 0 else dT/(2*H)*(time - 1);
    error = rotor.SPEED - SPEED_expected;
    connect(turbinePu.y, toNm.u) annotation (Line(points={{-79,0},{-72,0}}, color={0,0,127}));
    connect(toNm.y, turbine.tau) annotation (Line(points={{-49,0},{-42,0}}, color={0,0,127}));
    connect(turbine.flange, rotor.flange_a) annotation (Line(points={{-20,0},{0,0}}));
    connect(electricalPu.y, rotor.TELEC) annotation (Line(points={{-39,-50},{12,-50},{12,-24}}, color={0,0,127}));
    connect(angle0.y, rotor.ANGLE0) annotation (Line(points={{59,-50},{28,-50},{28,-24}}, color={0,0,127}));
    annotation (experiment(StopTime=3, Interval=0.001), Documentation(info="<html>
<p>The simplest possible check of the swing equation in <code>GeneratorRotor</code>. Turbine torque on flange_a, electrical torque Te on TELEC, exciter side (flange_b) free.</p>
<p><b>Expected:</b></p>
<ul>
<li>0&ndash;1 s: turbine torque = Te = 0.9 pu, so the net torque is zero and <b>SPEED stays exactly 0</b>.</li>
<li>After 1 s: net torque +0.1 pu, so the speed rises as a straight line, 2H&middot;dw/dt = 0.1 &rArr; <b>SPEED = 0.1/(2&middot;1.5)&middot;(t&minus;1) = 0.0333 pu/s</b> (0.0667 pu at 3 s). <code>error</code> stays at 0.</li>
</ul>
<p>Note on units: the flange needs N&middot;m, so the pu torque is multiplied by <code>rotor.Tb</code>. Feeding 0.9 N&middot;m instead of 0.9 pu leaves Te unbalanced and the rotor decelerates.</p></html>"));
  end TorqueStep;

  model HeldAtSynchronousSpeed
    "Exciter end held at synchronous speed: the torque measured at that end equals turbine torque minus Te"
    extends Modelica.Icons.Example;
    parameter Real Te = 0.9 "Electrical torque, pu";
    parameter Real dT = 0.1 "Turbine torque step, pu";
    inner OpenIPSL.Electrical.SystemBase SysData(S_b=100e6, fn=60)
      annotation (Placement(transformation(extent={{-100,80},{-60,100}})));
    DataCenterMG.ComponentInventory.Generation.GenUnit.GeneratorRotor rotor(M_b=100e6, H=1.5, D=0,
      steadyStateInit=false) "Speed is fixed from outside, so the rotor's own initialization is switched off"
      annotation (Placement(transformation(extent={{0,-20},{40,20}})));
    Modelica.Blocks.Sources.Step turbinePu(height=dT, offset=Te, startTime=1)
      annotation (Placement(transformation(extent={{-100,-10},{-80,10}})));
    Modelica.Blocks.Math.Gain toNm(k=rotor.Tb)
      annotation (Placement(transformation(extent={{-70,-10},{-50,10}})));
    Modelica.Mechanics.Rotational.Sources.Torque turbine(useSupport=false)
      annotation (Placement(transformation(extent={{-40,-10},{-20,10}})));
    Modelica.Blocks.Sources.Constant electricalPu(k=Te)
      annotation (Placement(transformation(extent={{-60,-60},{-40,-40}})));
    Modelica.Blocks.Sources.Constant angle0(k=0)
      annotation (Placement(transformation(extent={{100,-60},{80,-40}})));
    Modelica.Mechanics.Rotational.Sensors.TorqueSensor excSide "Torque leaving the rotor at the exciter end"
      annotation (Placement(transformation(extent={{50,-10},{70,10}})));
    Modelica.Mechanics.Rotational.Sources.ConstantSpeed synchronous(w_fixed=0, phi(fixed=true, start=0))
      "Synchronous speed = 0 in the rotor's reference frame (NOT 2*pi*f)"
      annotation (Placement(transformation(extent={{100,-10},{80,10}})));
    Real T_exc_pu "Torque at the exciter end, pu";
  equation
    T_exc_pu = excSide.tau/rotor.Tb;
    connect(turbinePu.y, toNm.u) annotation (Line(points={{-79,0},{-72,0}}, color={0,0,127}));
    connect(toNm.y, turbine.tau) annotation (Line(points={{-49,0},{-42,0}}, color={0,0,127}));
    connect(turbine.flange, rotor.flange_a) annotation (Line(points={{-20,0},{0,0}}));
    connect(electricalPu.y, rotor.TELEC) annotation (Line(points={{-39,-50},{12,-50},{12,-24}}, color={0,0,127}));
    connect(angle0.y, rotor.ANGLE0) annotation (Line(points={{79,-50},{28,-50},{28,-24}}, color={0,0,127}));
    connect(rotor.flange_b, excSide.flange_a) annotation (Line(points={{40,0},{50,0}}));
    connect(excSide.flange_b, synchronous.flange) annotation (Line(points={{70,0},{80,0}}));
    annotation (experiment(StopTime=3, Interval=0.001), Documentation(info="<html>
<p>Reproduces the test tried in the 2026-11-20 meeting, with the two points that made it fail fixed:</p>
<ol>
<li>The rotor's flanges are in the <b>synchronous reference frame</b>: synchronous speed is <code>w = 0</code>, not 2&pi;f (377 rad/s).</li>
<li>When a source fixes the speed of a flange, the rotor must not also fix its own initial speed: set <code>steadyStateInit = false</code> (otherwise the initial system is over-determined).</li>
</ol>
<p><b>Expected:</b> SPEED = 0 all the time (held). The torque that has to leave through the exciter end is turbine torque &minus; Te:
<b>T_exc_pu = 0</b> before 1 s and <b>0.1 pu</b> after 1 s.</p></html>"));
  end HeldAtSynchronousSpeed;

  model SingleVsSplit
    "Same torque step on GeneratorRotor and on GeneratorRotorSplit with a very stiff rotor body: speeds must coincide"
    extends Modelica.Icons.Example;
    parameter DataCenterMG.ComponentInventory.Generation.Examples.Data.FBMData d;
    parameter Real Ksplit = 1e4 "Very stiff rotor body, pu/rad (lower it, e.g. 200, to see the two models separate)";
    parameter Real Te = 0.9;
    parameter Real dT = 0.1;
    inner OpenIPSL.Electrical.SystemBase SysData(S_b=100e6, fn=60)
      annotation (Placement(transformation(extent={{-100,80},{-60,100}})));
    Modelica.Blocks.Sources.Step turbinePu(height=dT, offset=Te, startTime=1)
      annotation (Placement(transformation(extent={{-90,40},{-70,60}})));
    Modelica.Blocks.Math.Gain toNm(k=single.Tb)
      annotation (Placement(transformation(extent={{-60,40},{-40,60}})));
    Modelica.Blocks.Sources.Constant electricalPu(k=Te)
      annotation (Placement(transformation(extent={{-88,-70},{-68,-50}})));
    Modelica.Blocks.Sources.Constant angle0(k=0)
      annotation (Placement(transformation(extent={{100,-70},{80,-50}})));

    Modelica.Mechanics.Rotational.Sources.Torque turbine1(useSupport=false)
      annotation (Placement(transformation(extent={{-20,40},{0,60}})));
    DataCenterMG.ComponentInventory.Generation.GenUnit.GeneratorRotor single(M_b=d.M_b, H=d.Hgen, D=0)
      "One inertia"
      annotation (Placement(transformation(extent={{10,40},{30,60}})));
    DataCenterMG.ComponentInventory.Generation.SHAF25.Shaft_Scalable exciter1(N=1, M_b=d.M_b, H={d.Hexc}, K={d.Kexc})
      annotation (Placement(transformation(extent={{60,40},{40,60}})));

    Modelica.Mechanics.Rotational.Sources.Torque turbine2(useSupport=false)
      annotation (Placement(transformation(extent={{-20,-30},{0,-10}})));
    DataCenterMG.ComponentInventory.Generation.GenUnit.GeneratorRotorSplit split(M_b=d.M_b, H=d.Hgen, D=0,
      alpha=0.5, Ksplit=Ksplit, Dsplit=0) "Two halves, very stiff body"
      annotation (Placement(transformation(extent={{10,-30},{30,-10}})));
    DataCenterMG.ComponentInventory.Generation.SHAF25.Shaft_Scalable exciter2(N=1, M_b=d.M_b, H={d.Hexc}, K={d.Kexc})
      annotation (Placement(transformation(extent={{60,-30},{40,-10}})));
    Real dSPEED "split.SPEED - single.SPEED, pu";
    Real dANGLE "split.ANGLE - single.ANGLE, rad";
  equation
    dSPEED = split.SPEED - single.SPEED;
    dANGLE = split.ANGLE - single.ANGLE;
    connect(turbinePu.y, toNm.u) annotation (Line(points={{-69,50},{-62,50}},
                                                                            color={0,0,127}));
    connect(toNm.y, turbine1.tau) annotation (Line(points={{-39,50},{-22,50}},                 color={0,0,127}));
    connect(toNm.y, turbine2.tau) annotation (Line(points={{-39,50},{-30,50},{
            -30,-20},{-22,-20}},                                                                 color={0,0,127}));
    connect(turbine1.flange, single.flange_a) annotation (Line(points={{0,50},{
            10,50}}));
    connect(single.flange_b, exciter1.flange_b) annotation (Line(points={{30,50},
            {40,50}}));
    connect(turbine2.flange, split.flange_a) annotation (Line(points={{0,-20},{
            10,-20}}));
    connect(split.flange_b, exciter2.flange_b) annotation (Line(points={{30,-20},
            {40,-20}}));
    connect(electricalPu.y, single.TELEC) annotation (Line(points={{-67,-60},{
            -60,-60},{-60,20},{16,20},{16,38}},                                                                 color={0,0,127}));
    connect(electricalPu.y, split.TELEC) annotation (Line(points={{-67,-60},{16,
            -60},{16,-32}},                                                                   color={0,0,127}));
    connect(angle0.y, single.ANGLE0) annotation (Line(points={{79,-60},{70,-60},
            {70,20},{24,20},{24,38}},                                                                     color={0,0,127}));
    connect(angle0.y, split.ANGLE0) annotation (Line(points={{79,-60},{24,-60},
            {24,-32}},                                                                    color={0,0,127}));
    annotation (experiment(StopTime=3, Interval=0.0002, Tolerance=1e-08), Documentation(info="<html>
<p>The check proposed in the 2026-11-20 meeting: the split rotor is only trustworthy if it reduces to the one-inertia rotor when the rotor body is made very stiff.</p>
<p>Both rotors use the FBM generator (Hgen) and exciter (Hexc, Kexc) data and get the same turbine torque step (0.9 &rarr; 1.0 pu at 1 s) against Te = 0.9 pu.</p>
<p><b>Expected:</b> with Ksplit = 1e4, both speeds rise as 0.1/(2&middot;(Hgen+Hexc)) &asymp; 0.0554 pu/s after 1 s plus a small GEN&ndash;EXC oscillation, and <b>dSPEED, dANGLE stay near zero</b> (|dSPEED| &lt; 1e-4 pu).
Lower Ksplit (e.g. 200) and a visible rotor-body oscillation appears in <code>split.T_gen</code> and dSPEED, while the mean speed is still the same (the total inertia is unchanged).</p></html>"));
  end SingleVsSplit;
end GeneratorRotor;
