%% Select window of analysis

for i = 1:28 

cfg         = [];
cfg.latency = [0 0.5]; % windows to select: 0-0.5 0.5-1 1-1.5 1.5-2 2-2.5 2.5-3

ERrS_entero_1 = ft_selectdata(cfg, ERrS_entero{i});

end

for i = 1:32

cfg         = [];
cfg.latency = [0 0.5]; % windows to select: 0-0.5 0.5-1 1-1.5 1.5-2 2-2.5 2.5-3

ERrS_estero_1 = ft_selectdata(cfg, ERrS_estero{i});

end

%% Mean 

for i = 1:28

cfg         = [];

ERrS_entero_1 = ft_timelockanalysis(cfg, ERrS_entero_1);

end

for i = 1:32

cfg         = [];

ERrS_estero_1 = ft_timelockanalysis(cfg, ERrS_estero_1);

end

%% Statistic

nsubj_estero = 32;
nsubj_entero = 28;

design = [ones(1, nsubj_estero) ones(1, nsubj_entero) * 2];

cfg                  = [];
cfg.latency          = [0 0.5]; % windows to test: 0-0.5 0.5-1 1-1.5 1.5-2 2-2.5 2.5-3
cfg.avgovertime      = 'yes';
cfg.parameter        = 'avg';
cfg.method           = 'montecarlo';
cfg.clusterthreshold = 'nonparametric_common';
cfg.correctm         = 'no';
cfg.clusteralpha     = 0.05;
cfg.clusterstatistic = 'maxsum';
cfg.minnbchan        = 0;
cfg.tail             = 0;
cfg.clustertail      = 0;
cfg.alpha            = 0.05;
cfg.correcttail      = 'alpha';
cfg.numrandomization = 5000;
cfg.statistic        = 'ft_statfun_indepsamplesT';
cfg.design           = design;
cfg.ivar             = 2; 

[stat] = ft_timelockstatistics(cfg, ERrS_estero_1, ERrS_entero_1);
