ft_defaults;

filename = {'aleacc_HDT_elab_all.set'...
'alecos_HDT_elab_all.set'...
'annqun_HDT_elab_all.set'...
'basbay_HDT_elab_all.set'...
'camdim_HDT_elab_all.set'...
'chimas_HDT_elab_all.set'...
'chrdur_HDT_elab_all.set'...
'dandei_HDT_elab_all.set'...
'domvos_HDT_elab_all.set'...
'donpap_HDT_elab_all.set'...
'elever_HDT_elab_all.set'...
'elicon_HDT_elab_all.set'...
'fabbal_HDT_elab_all.set'...
'fedvit_HDT_elab_all.set'...
'framon_HDT_elab_all.set'...
'framus_HDT_elab_all.set'...
'fratel_HDT_elab_all.set'...
'gabdel_HDT_elab_all.set'...
'giadip_HDT_elab_all.set'...
'mirmus_HDT_elab_all.set'...
'rebmas_HDT_elab_all.set'...
'robcap_HDT_elab_all.set'...
'sarmus_HDT_elab_all.set'...
'sarpag_HDT_elab_all.set'...
'sarsan_HDT_elab_all.set'...
'simbat_HDT_elab_all.set'...
'vallop_HDT_elab_all.set'...
'valzag_HDT_elab_all.set'};

nsubj = length(filename);

for i = 1:nsubj

cfg                     = [];
cfg.dataset             = filename{i};
cfg.trialfun            = 'ft_trialfun_general';
cfg.trialdef.eventtype  = 'trigger';
cfg.channel             = 3;
cfg.trialdef.eventvalue = 9;
cfg.trialdef.prestim    = 2;
cfg.trialdef.poststim   = 7;

cfg = ft_definetrial(cfg);

data_clean_entero{i} = ft_preprocessing(cfg);

end

% baseline correction

for i = 1:nsubj

cfg                    = [];
cfg.demean             = 'yes';
cfg.baselinewindow     = [-0.5 0];

data_clean_entero{i} = ft_preprocessing(cfg, data_clean_entero{i});

end

for i = 1:nsubj

cfg = [];

erp_clean_entero{i} = ft_timelockanalysis(cfg, data_clean_entero{i});

end

erp_entero = ft_timelockgrandaverage(cfg, erp_clean_entero{:});

%% ERrS for correct and icorrect trials

response_data = readtable("C:\Users\FrancescaDP\Documents\HDT\accuracy.xlsx");
responses = table2array(response_data);

erp_clean_entero_correct = erp_clean_entero;  
erp_clean_entero_incorrect = erp_clean_entero;  

for i = 1:nsubj
   correct_trials = [];
   incorrect_trials = [];
   
   for h = 1:length(data_clean_entero{i}.trial)
       if responses(h, i) == 1  % correct
           correct_trials = [correct_trials; erp_clean_entero{1, i}.trial(h, :)];
       elseif responses(h, i) == 0  % incorrect
           incorrect_trials = [incorrect_trials; erp_clean_entero{1, i}.trial(h, :)];
       end
   end
   
   erp_clean_entero_correct{1, i}.trial = correct_trials;
   erp_clean_entero_correct{1, i}.avg = mean(correct_trials, 1);
   
   erp_clean_entero_incorrect{1, i}.trial = incorrect_trials;
   erp_clean_entero_incorrect{1, i}.avg = mean(incorrect_trials, 1);
end

subj_erp_correct = zeros(28, 2304);
subj_erp_incorrect = zeros(28, 2304);

for i = 1:nsubj
   subj_erp_correct(i, :) = erp_clean_entero_correct{1, i}.avg;
end
for i = 1:nsubj
   subj_erp_incorrect(i, :) = erp_clean_entero_incorrect{1, i}.avg;
end

erp_entero_correct = ft_timelockgrandaverage(cfg, erp_clean_entero_correct{:});
erp_entero_incorrect = ft_timelockgrandaverage(cfg, erp_clean_entero_incorrect{:});

%% Permutation-based t-test

design = [1:nsubj 1:nsubj; ones(1,nsubj) ones(1,nsubj)*2];

cfg                  = [];
cfg.latency          = [0 0.5]; % windows to test: 0-0.5, 0.5-1, 1-1.5, 1.5-2, 2-2.5, 2.5-3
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
cfg.statistic        = 'ft_statfun_depsamplesT';
cfg.design           = design;
cfg.ivar             = 2;

[stat] = ft_timelockstatistics(cfg, erp_entero_correct{:}, erp_entero_incorrect{:});
