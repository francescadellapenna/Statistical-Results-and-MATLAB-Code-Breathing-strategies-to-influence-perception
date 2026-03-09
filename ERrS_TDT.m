ft_defaults;

filename = {'aleacc_NearT_elab_all.set'...
'alecos_NearT_elab_all.set'...
'annqun_NearT_elab_all.set'...
'basbay_NearT_elab_all.set'...
'camdim_NearT_elab_all.set'...
'cardel_NearT_elab_all.set'...
'chimas_NearT_elab_all.set'...
'chrdur_NearT_elab_all.set'...
'domvos_NearT_elab_all.set'...
'donpap_NearT_elab_all.set'...
'elever_NearT_elab_all.set'...
'elicon_NearT_elab_all.set'...
'fabbal_NearT_elab_all.set'...
'fedvit_NearT_elab_all.set'...
'fratel_NearT_elab_all.set'...
'gabdel_NearT_elab_all.set'...
'giadip_NearT_elab_all.set'...
'giofon_NearT_elab_all.set'...
'marcen_NearT_elab_all.set'...
'mirmus_NearT_elab_all.set'...
'mirros_NearT_elab_all.set'...
'mirter_NearT_elab_all.set'...
'nicsil_NearT_elab_all.set'...
'robcap_NearT_elab_all.set'...
'robsto_NearT_elab_all.set'...
'samdic_NearT_elab_all.set'...
'sarpag_NearT_elab_all.set'...
'sarsan_NearT_elab_all.set'...
'sofric_NearT_elab_all.set'...
'vallop_NearT_elab_all.set'...
'valzag_NearT_elab_all.set'...
'yurmid_NearT_elab_all.set'};

nsubj = length(filename);

for i = 1:nsubj

cfg                     = [];
cfg.dataset             = filename{i};
cfg.trialfun            = 'ft_trialfun_general';
cfg.trialdef.eventtype  = 'trigger';
cfg.channel             = 3;
cfg.trialdef.eventvalue = 7;
cfg.trialdef.prestim    = 2;
cfg.trialdef.poststim   = 7;

cfg = ft_definetrial(cfg);

data_clean_estero{i} = ft_preprocessing(cfg);

end

% baseline correction

for i = 1:nsubj

cfg                    = [];
cfg.demean             = 'yes';
cfg.baselinewindow     = [-0.5 0];

data_clean_estero{i} = ft_preprocessing(cfg, data_clean_estero{i});

end

for i = 1:nsubj

cfg = [];

erp_clean_estero{i} = ft_timelockanalysis(cfg, data_clean_estero{i});

end

erp_estero = ft_timelockgrandaverage(cfg, erp_clean_estero{:});

%% ERrS for correct and icorrect trials

response_data = readtable("C:\Users\FrancescaDP\Documents\TDT\accuracy.xlsx");
responses = table2array(response_data);

erp_clean_estero_correct = erp_clean_estero;  
erp_clean_estero_incorrect = erp_clean_estero;  

for i = 1:nsubj
   correct_trials = [];
   incorrect_trials = [];
   
   for h = 1:length(data_clean_estero{i}.trial)
       if responses(h, i) == 1  % correct
           correct_trials = [correct_trials; erp_clean_estero{1, i}.trial(h, :)];
       elseif responses(h, i) == 0  % incorrect
           incorrect_trials = [incorrect_trials; erp_clean_estero{1, i}.trial(h, :)];
       end
   end
   
   erp_clean_estero_correct{1, i}.trial = correct_trials;
   erp_clean_estero_correct{1, i}.avg = mean(correct_trials, 1);
   
   erp_clean_estero_incorrect{1, i}.trial = incorrect_trials;
   erp_clean_estero_incorrect{1, i}.avg = mean(incorrect_trials, 1);
end

subj_erp_correct = zeros(32, 1536);
subj_erp_incorrect = zeros(32, 1536);

for i = 1:nsubj
   subj_erp_correct(i, :) = erp_clean_estero_correct{1, i}.avg;
end
for i = 1:nsubj
   subj_erp_incorrect(i, :) = erp_clean_estero_incorrect{1, i}.avg;
end

erp_estero_correct = ft_timelockgrandaverage(cfg, erp_clean_estero_correct{:});
erp_estero_incorrect = ft_timelockgrandaverage(cfg, erp_clean_estero_incorrect{:});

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

[stat] = ft_timelockstatistics(cfg, erp_estero_correct{:}, erp_estero_incorrect{:});
