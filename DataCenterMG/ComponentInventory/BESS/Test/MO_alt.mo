within DataCenterMG.ComponentInventory.BESS.Test;
model MO_alt
  "Test GFC_REGF_A1_Light within a power system modeled using OpenIPSL"
  extends Modelica.Icons.Example;
  extends OpenIPSL.Tests.BaseClasses.SMIB(SysData(fn=60), pwFault(
      R=1e-6,
      X=1e-3,
      t1=32.0,
      t2=32.15),
    break SysData);
  nypaAGILeComponents.Interfaces.Opal2OpenIPSL opal2OpenIPSL
    annotation (Placement(transformation(extent={{-48,-6},{-36,6}})));
  Modelica.Blocks.Sources.Ramp Vref_up(
    height=0.05,
    duration=2,
    offset=0.5,
    startTime=40)
    annotation (Placement(transformation(extent={{-160,10},{-140,30}})));
  Modelica.Blocks.Sources.Ramp Vref_down(
    height=0.05,
    duration=2,
    offset=0.5,
    startTime=46)
    annotation (Placement(transformation(extent={{-160,-30},{-140,-10}})));
  Modelica.Blocks.Math.Add add
    annotation (Placement(transformation(extent={{-128,10},{-114,24}})));
  nypaAGILeComponents.Components.GFC_REGF_A1.Modelica.GFC_REGF_A1_All_Features
    GFM annotation (Placement(transformation(extent={{-100,-20},{-60,20}})));
  Modelica.Blocks.Sources.Ramp Pramp(
    height=0.2,
    duration=2.5,
    offset=0.4,
    startTime=5.0)
    annotation (Placement(transformation(extent={{-160,-70},{-140,-50}})));
equation
  connect(GEN1.p, opal2OpenIPSL.pwPinB)
    annotation (Line(points={{-30,0},{-35.4,0}}, color={0,0,255}));
  connect(GFM.p1, opal2OpenIPSL.pwPinA)
    annotation (Line(points={{-56,0},{-48.6,0}}, color={0,0,0}));
  connect(GFM.Vref, add.y) annotation (Line(points={{-103.2,12},{-108,12},{-108,
          17},{-113.3,17}}, color={0,0,127}));
  connect(Vref_up.y, add.u1) annotation (Line(points={{-139,20},{-138,21.2},{
          -129.4,21.2}}, color={0,0,127}));
  connect(Vref_down.y, add.u2) annotation (Line(points={{-139,-20},{-132,-20},{
          -132,12},{-129.4,12},{-129.4,12.8}}, color={0,0,127}));
  connect(Pramp.y, GFM.Pref) annotation (Line(points={{-139,-60},{-120,-60},{
          -120,-12},{-103.2,-12}}, color={0,0,127}));
  annotation (experiment(
      StopTime=60,
      __Dymola_NumberOfIntervals=5000,
      __Dymola_Algorithm="Dassl"),                                 Diagram(
        coordinateSystem(extent={{-200,-100},{100,100}}, initialScale=0.5)),
    __Dymola_Commands(file(
        description="Plots simulation results",
        ensureSimulated=true,
        autoRun=true) = "Resources/Plotting/plot_sys_qlim_mo.mos"
        "Plot Results"));
end MO_alt;
