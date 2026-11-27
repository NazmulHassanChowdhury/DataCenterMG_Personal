within DataCenterMG.ComponentInventory.DataCenterLoads.Signals;
block LoadProfilePlayback
  "Plays back a measured or synthetic IT-load profile (phasor-domain counterpart of PNNL load_playback)"
  extends Modelica.Blocks.Icons.Block;
  import Modelica.Units.SI;

  parameter Boolean tableOnFile = false "= true, if table is read from file"
    annotation (Dialog(group="Profile data"));
  parameter Real table[:, :] = [0, 1; 1, 1]
    "Profile [time (s), P (pu of P_ref)], used if tableOnFile = false"
    annotation (Dialog(group="Profile data", enable=not tableOnFile));
  parameter String tableName = "NoName" "Table name in the file"
    annotation (Dialog(group="Profile data", enable=tableOnFile));
  parameter String fileName = "NoName" "File with the profile (.txt or .mat)"
    annotation (Dialog(group="Profile data", enable=tableOnFile,
      loadSelector(filter="Text files (*.txt);;MATLAB MAT-files (*.mat)",
      caption="Open file with the load profile")));
  parameter Integer column = 2 "Column of the table holding the power"
    annotation (Dialog(group="Profile data"));
  parameter OpenIPSL.Types.PerUnit P_ref = 1
    "Profile value that corresponds to the power-flow consumption P_0";
  parameter SI.Time t_start = 1
    "Playback starts at this time; profile time 0 is mapped to t_start";

  Modelica.Blocks.Interfaces.RealOutput y
    "Load multiplier, relative to P_ref (=1 before t_start)"
    annotation (Placement(transformation(extent={{100,-10},{120,10}})));

protected
  Modelica.Blocks.Sources.CombiTimeTable profile(
    final tableOnFile=tableOnFile,
    final table=table,
    final tableName=tableName,
    final fileName=fileName,
    final columns={column},
    final smoothness=Modelica.Blocks.Types.Smoothness.LinearSegments,
    final extrapolation=Modelica.Blocks.Types.Extrapolation.HoldLastPoint,
    final shiftTime=t_start)
    annotation (Placement(transformation(extent={{-20,-10},{0,10}})));
equation
  assert(P_ref > 0, "LoadProfilePlayback: P_ref must be positive");
  y = if time < t_start then 1 else profile.y[1]/P_ref;
  annotation (
    Icon(graphics={Line(points={{-80,-40},{-60,20},{-50,-10},{-30,40},{-20,0},{0,30},
              {20,-20},{40,30},{60,10},{80,20}}, color={0,0,127}),
                   Text(extent={{-100,-70},{100,-100}}, textString="playback")}),
    Documentation(info="<html>
<p>Plays a two-column profile <code>[time, P]</code> (inline or from file) as a load
multiplier <code>y = P(t)/P_ref</code>, linearly interpolated and held after the last
sample. Set <code>P_ref</code> to the profile value that the power flow was solved for,
so that <code>y = 1</code> at <code>t_start</code> and the model starts in steady state.
Use this block instead of
<a href=\"modelica://DataCenterMG.DataCenterLoads.Signals.AITrainingPulse\">AITrainingPulse</a>
when a real or synthetic profile (e.g. NERC/PNNL waveforms, a GE-supplied profile) is
available. When the model is exported as an FMU, connecting an external input instead
of this block lets the FMU user drive the profile.</p>
</html>"));
end LoadProfilePlayback;
