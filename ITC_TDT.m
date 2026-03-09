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

% bandpass and hilbert

for i = 1:nsubj

cfg            = [];
cfg.bpfilter   = 'yes';
cfg.bpfreq     = [0.1 0.6];
cfg.hilbert    = 'complex';
cfg.bpfilttype = 'firws';
cfg.keeptrials = 'yes';

data_hilbert_estero{i} = ft_preprocessing(cfg, data_clean_estero{i});

end

hilbert_estero = [];
subj_phase_estero = [];

for i = 1:nsubj

   for k = 1:length(data_hilbert_estero{1,i}.trial)

   hilbert_estero = [hilbert_estero; data_hilbert_estero{1,i}.trial{1,k}(1,:)];
   
   end

   subj_phase_estero = [subj_phase_estero; abs(mean(exp(1i*angle(hilbert_estero)),1))];
   
   hilbert_estero = [];

end

% Baseline correction (-0.5 0)

mean_baseline_estero = zeros(nsubj, 1);

for i = 1:nsubj
    mean_baseline_estero(i) = mean(subj_phase_estero(i, 385:513));
end

subj_phase_estero_norm = subj_phase_estero ./ mean_baseline_estero;

ITC_estero_norm = mean(subj_phase_estero_norm);
ITC_estero = mean(subj_phase_estero);

%% ITC for correct and incorrect trials

response_data = readtable("C:\Users\FrancescaDP\Documents\TDT\accuracy.xlsx");
responses = table2array(response_data);

data_hilbert_estero_correct = cell(1, nsubj);
data_hilbert_estero_incorrect = cell(1, nsubj);

for i = 1:nsubj
    
    correct_idx = 1;
    incorrect_idx = 1;
    
    for h = 1:length(data_hilbert_estero{i}.trial)
        if responses(h, i) == 1 % correct
            data_hilbert_estero_correct{i}{correct_idx} = data_hilbert_estero{1,i}.trial{1,h};
            correct_idx = correct_idx + 1;
        elseif responses(h, i) == 0 % incorrect
            data_hilbert_estero_incorrect{i}{incorrect_idx} = data_hilbert_estero{1,i}.trial{1,h};           
            incorrect_idx = incorrect_idx + 1;
        end
    end
end

hilbert_estero_correct = [];
subj_phase_estero_correct = [];

for i = 1:nsubj

   for k = 1:length(data_hilbert_estero_correct{1,i})
   hilbert_estero_correct = [hilbert_estero_correct; data_hilbert_estero_correct{1, i}{1, k}];
   end

   subj_phase_estero_correct = [subj_phase_estero_correct; abs(mean(exp(1i*angle(hilbert_estero_correct)),1))];
   hilbert_estero_correct = [];

end

hilbert_estero_incorrect = [];
subj_phase_estero_incorrect = [];

for i = 1:nsubj

   for j = 1:length(data_hilbert_estero_incorrect{1,i})
   hilbert_estero_incorrect = [hilbert_estero_incorrect; data_hilbert_estero_incorrect{1, i}{1, j}];
   end

   subj_phase_estero_incorrect = [subj_phase_estero_incorrect; abs(mean(exp(1i*angle(hilbert_estero_incorrect)),1))];
   hilbert_estero_incorrect = [];

end

% Baseline correction (-0.5 0)

mean_baseline_estero_correct = zeros(nsubj, 1);

for i = 1:nsubj
    mean_baseline_estero_correct(i) = mean(subj_phase_estero_correct(i, 385:513));
end

subj_phase_estero_norm_correct = subj_phase_estero_correct ./ mean_baseline_estero_correct;

mean_baseline_estero_incorrect = zeros(nsubj, 1);

for i = 1:nsubj
    mean_baseline_estero_incorrect(i) = mean(subj_phase_estero_incorrect(i, 385:513));
end

subj_phase_estero_norm_incorrect = subj_phase_estero_incorrect ./ mean_baseline_estero_incorrect;

ITC_estero_correct = mean(subj_phase_estero_correct);
ITC_estero_incorrect = mean(subj_phase_estero_incorrect);

ITC_estero_norm_correct = mean(subj_phase_estero_norm_correct);
ITC_estero_norm_incorrect = mean(subj_phase_estero_norm_incorrect);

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

[stat] = ft_timelockstatistics(cfg, ITC_estero_correct{:}, ITC_estero_incorrect{:});
