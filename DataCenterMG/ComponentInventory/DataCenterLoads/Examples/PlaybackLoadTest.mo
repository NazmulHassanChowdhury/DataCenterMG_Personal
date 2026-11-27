within DataCenterMG.ComponentInventory.DataCenterLoads.Examples;
model PlaybackLoadTest "Data center driven by a played-back load profile (NERC-style fast ramp)"
  extends Modelica.Icons.Example;
  inner OpenIPSL.Electrical.SystemBase SysData(S_b=100e6, fn=60)
    annotation (Placement(transformation(extent={{-100,80},{-60,100}})));
  OpenIPSL.Electrical.Buses.InfiniteBus infiniteBus(v_0=1, angle_0=0)
    annotation (Placement(transformation(extent={{-90,-10},{-70,10}})));
  OpenIPSL.Electrical.Branches.PwLine line(R=0.001, X=0.1, G=0, B=0)
    annotation (Placement(transformation(extent={{-36,-4},{-24,4}})));
  OpenIPSL.Electrical.Buses.Bus DC(v_0=dataCenter.v_0, angle_0=dataCenter.angle_0)
    annotation (Placement(transformation(extent={{0,-10},{20,10}})));
  Loads.DataCenterLoad dataCenter(
    P_0=80e6,
    Q_0=10e6,
    v_0=0.9857536,
    angle_0=-0.08114376,
    PUE=1.3,
    useExternalProfile=true) annotation (Placement(transformation(extent={{0,-50},{20,-30}})));
  Signals.LoadProfilePlayback profile(
    table=[0, 1.0; 0.5, 1.0; 0.75, 0.525; 1.5, 0.525; 1.6, 0.9; 2.6, 0.9; 2.7, 0.4; 4, 0.4],
    P_ref=1.0,
    t_start=1) "Ramp down at 1.9 pu/s for 250 ms (NERC fastest ramp), then steps"
    annotation (Placement(transformation(extent={{-50,-50},{-30,-30}})));
equation
  connect(infiniteBus.p, line.p) annotation (Line(points={{-70,0},{-35.4,0}}, color={0,0,255}));
  connect(line.n, DC.p) annotation (Line(points={{-24.6,0},{10,0}}, color={0,0,255}));
  connect(dataCenter.p, DC.p) annotation (Line(points={{10,-30},{10,0}}, color={0,0,255}));
  connect(profile.y, dataCenter.uIT) annotation (Line(points={{-29,-40},{-2,-40}}, color={0,0,127}));
  annotation (experiment(StopTime=6, Interval=0.001),
    Documentation(info="<html>
<p>Same network as
<a href=\"modelica://DataCenterMG.DataCenterLoads.Examples.SMIB_DataCenter\">SMIB_DataCenter</a>,
with the IT load driven by an inline profile through
<a href=\"modelica://DataCenterMG.DataCenterLoads.Signals.LoadProfilePlayback\">LoadProfilePlayback</a>.
The first segment reproduces the NERC observation of a demand change of 1.9&nbsp;pu/s
sustained for about 250&nbsp;ms. Replace the table with a measured profile
(<code>tableOnFile=true</code>) for real cases.</p>
</html>"));
end PlaybackLoadTest;
