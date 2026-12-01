within DataCenterMG.ComponentInventory.Generation.GenUnit;
model GeneratorRotorSplit
  "Generator rotor as TWO halves (turbine side, exciter side) joined by a spring-damper; total inertia unchanged"
  extends BaseClasses.PartialGeneratorRotor;
  parameter Real alpha = 0.5 "Share of H (and of Te) on the turbine-side half; 0.5 = split in the middle"
    annotation (Dialog(group="Rotor split"));
  parameter Real Ksplit = 200 "Stiffness of the rotor body between the halves, pu torque per electrical rad"
    annotation (Dialog(group="Rotor split"));
  parameter Real Dsplit = 0 "Damping of the rotor body between the halves, pu torque per pu speed"
    annotation (Dialog(group="Rotor split"));
  Modelica.Mechanics.Rotational.Components.Inertia rotorT(J=alpha*J) "Turbine-side half of the rotor"
    annotation (Placement(transformation(extent={{-50,-10},{-30,10}})));
  Modelica.Mechanics.Rotational.Components.Inertia rotorE(J=(1 - alpha)*J) "Exciter-side half of the rotor"
    annotation (Placement(transformation(extent={{50,-10},{70,10}})));
  Modelica.Mechanics.Rotational.Sensors.TorqueSensor bodyTorque "Torque transmitted through the rotor body"
    annotation (Placement(transformation(extent={{-20,-10},{0,10}})));
  Modelica.Mechanics.Rotational.Components.SpringDamper body(
    c=Ksplit*Tb*pole_no/2, d=Dsplit*Tb/wm, stateSelect=StateSelect.prefer)
    "Rotor body between the two halves"
    annotation (Placement(transformation(extent={{10,-10},{30,10}})));
  Modelica.Mechanics.Rotational.Sources.Torque electricalT(useSupport=false)
    "Share alpha of the electrical torque (and damping) on the turbine-side half"
    annotation (Placement(transformation(extent={{-86,-50},{-66,-30}})));
  Modelica.Mechanics.Rotational.Sources.Torque electricalE(useSupport=false)
    "Share (1 - alpha) of the electrical torque (and damping) on the exciter-side half"
    annotation (Placement(transformation(extent={{50,-50},{70,-30}})));
initial equation
  if steadyStateInit then
    alpha*rotorT.phi + (1 - alpha)*rotorE.phi = ANGLE0*2/pole_no "Centre of mass starts at the machine's angle";
    rotorT.w = 0 "Start at synchronous speed";
    rotorE.w = 0;
    der(rotorT.w) = der(rotorE.w) "Body starts with its steady-state twist";
  end if;
equation
  // Each half: J_half*der(w_half) = shaft torque at its end +- body torque - share*(Te + Tdamp)*Tb.
  // Summing both halves gives the same swing equation as GeneratorRotor.
  electricalT.tau = -alpha*(TELEC + Tdamp)*Tb;
  electricalE.tau = -(1 - alpha)*(TELEC + Tdamp)*Tb;
  SPEED = (alpha*rotorT.w + (1 - alpha)*rotorE.w)/wm "Speed of the centre of mass";
  ANGLE = (alpha*rotorT.phi + (1 - alpha)*rotorE.phi)*pole_no/2 "Angle of the centre of mass";
  PHI = {rotorT.phi, rotorE.phi}*pole_no/2;
  T_gen = bodyTorque.tau/Tb;
  connect(flange_a, rotorT.flange_a) annotation (Line(points={{-100,0},{-50,0}}));
  connect(rotorT.flange_b, bodyTorque.flange_a) annotation (Line(points={{-30,0},
          {-20,0}}));
  connect(bodyTorque.flange_b, body.flange_a) annotation (Line(points={{0,0},{
          10,0}}));
  connect(body.flange_b, rotorE.flange_a) annotation (Line(points={{30,0},{50,0}}));
  connect(rotorE.flange_b, flange_b) annotation (Line(points={{70,0},{100,0}}));
  connect(electricalT.flange, rotorT.flange_a) annotation (Line(points={{-66,-40},
          {-60,-40},{-60,0},{-50,0}}));
  connect(electricalE.flange, rotorE.flange_b) annotation (Line(points={{70,-40},
          {80,-40},{80,0},{70,0}}));
  annotation (Icon(graphics={Rectangle(extent={{-60,50},{-10,-50}}, lineColor={0,0,0}, fillColor={0,90,180}, fillPattern=FillPattern.Solid),
        Rectangle(extent={{10,50},{60,-50}}, lineColor={0,0,0}, fillColor={0,90,180}, fillPattern=FillPattern.Solid),
        Line(points={{-10,0},{-6,10},{-2,-10},{2,10},{6,-10},{10,0}}),
        Text(extent={{-90,-60},{90,-90}}, textString="2H = %H, K = %Ksplit")}),
    Documentation(info="<html>
<p>Same as <code>GeneratorRotor</code>, but the rotor body is split into two masses so the turbine and the exciter act on <b>different ends</b> of the generator:</p>
<pre>flange_a (turbine) - [rotorT: alpha*J] - spring Ksplit, Dsplit - [rotorE: (1-alpha)*J] - flange_b (exciter)</pre>
<p>The <b>total inertia is unchanged</b> (alpha&middot;J + (1&minus;alpha)&middot;J = J). The electrical torque acts along the whole rotor body, so it is shared in the same ratio as the inertia: alpha on the turbine half, 1&minus;alpha on the exciter half. Adding the two halves gives back the one-inertia swing equation; the only new physics is the twist of the rotor body, <code>T_gen</code>.</p>
<p>SPEED and ANGLE sent to the machine are those of the centre of mass.</p>
<p><b>Check:</b> as Ksplit &rarr; &infin; the two halves lock together and the result must equal <code>GeneratorRotor</code> (see <code>Tests.GeneratorRotor.SingleVsSplit</code>). Ksplit = 200 pu is illustrative (no FBM data for the rotor body).</p></html>"),
    Diagram(graphics={Line(
          points={{-90,-40},{-94,-40},{-94,-80},{-40,-80},{-40,-100}},
          color={0,0,255},
          pattern=LinePattern.Dash), Line(
          points={{46,-40},{40,-40},{40,-100}},
          color={0,0,255},
          pattern=LinePattern.Dash)}));
end GeneratorRotorSplit;
