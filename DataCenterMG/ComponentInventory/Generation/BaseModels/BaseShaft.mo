within DataCenterMG.ComponentInventory.Generation.BaseModels;
partial model BaseShaft "Two rotational flanges"
  Modelica.Mechanics.Rotational.Interfaces.Flange_a flange_a "Far end (turbine HP, or exciter)"
    annotation (Placement(transformation(extent={{-110,-10},{-90,10}})));
  Modelica.Mechanics.Rotational.Interfaces.Flange_b flange_b "Generator end"
    annotation (Placement(transformation(extent={{90,-10},{110,10}})));
end BaseShaft;
