clear; clc; close all;

data = readmatrix('ai_load.txt');

t = data(:,1);
y = data(:,2);

figure('Color','w','Position',[100 100 900 350])

plot(t, y, 'k', 'LineWidth', 2);

grid on
box on

xlabel('Time (s)','FontSize',12)
ylabel('Load (p.u.)','FontSize',12)
title('Synthetic AI Load Profile. Source: ON.energy','FontSize',13)

set(gca,...
    'FontSize',11,...
    'LineWidth',1,...
    'TickDir','out');

xlim([0 max(t)]);