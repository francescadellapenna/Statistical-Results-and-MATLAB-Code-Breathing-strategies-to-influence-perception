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

% bandpass and hilbert

for i = 1:nsubj

cfg            = [];
cfg.bpfilter   = 'yes';
cfg.bpfreq     = [0.1 0.6];
cfg.hilbert    = 'complex';
cfg.bpfilttype = 'firws';
cfg.keeptrials = 'yes';

data_hilbert_entero{i} = ft_preprocessing(cfg, data_clean_entero{i});

end

hilbert_entero = [];
subj_phase_entero = [];

for i = 1:nsubj

   for k = 1:length(data_hilbert_entero{1,i}.trial)
   
   hilbert_entero = [hilbert_entero; data_hilbert_entero{1,i}.trial{1,k}(1,:)];

   end

   subj_phase_entero = [subj_phase_entero; abs(mean(exp(1i*angle(hilbert_entero)),1))];

   hilbert_entero = [];

end

% Baseline correction (-0.5 0)

mean_baseline = zeros(nsubj, 1);

for i = 1:nsubj
    mean_baseline(i) = mean(subj_phase_entero(i, 385:513));
end

subj_phase_entero_norm = subj_phase_entero ./ mean_baseline;

ITC_entero_norm = mean(subj_phase_entero_norm);
ITC_entero = mean(subj_phase_entero);

%% ITC for correct and incorrect trials

response_data = readtable("C:\Users\FrancescaDP\Documents\HDT\accuracy.xlsx");
responses = table2array(response_data);

data_hilbert_entero_correct = cell(1, nsubj);
data_hilbert_entero_incorrect = cell(1, nsubj);

for i = 1:nsubj
    
    correct_idx = 1;
    incorrect_idx = 1;
    
    for h = 1:length(data_hilbert_entero{i}.trial)
        if responses(h, i) == 1  % correct
            data_hilbert_entero_correct{i}{correct_idx} = data_hilbert_entero{1,i}.trial{1,h};
            correct_idx = correct_idx + 1;
        elseif responses(h, i) == 0  % incorrect
            data_hilbert_entero_incorrect{i}{incorrect_idx} = data_hilbert_entero{1,i}.trial{1,h};           
            incorrect_idx = incorrect_idx + 1;
        end
    end
end

hilbert_entero_correct = [];
subj_phase_entero_correct = [];

for i = 1:nsubj

   for k = 1:length(data_hilbert_entero_correct{1,i})
   hilbert_entero_correct = [hilbert_entero_correct; data_hilbert_entero_correct{1, i}{1, k}];
   end

   subj_phase_entero_correct = [subj_phase_entero_correct; abs(mean(exp(1i*angle(hilbert_entero_correct)),1))];
   hilbert_entero_correct = [];

end

hilbert_entero_incorrect = [];
subj_phase_entero_incorrect = [];

for i = 1:nsubj

   for j = 1:length(data_hilbert_entero_incorrect{1,i})
   hilbert_entero_incorrect = [hilbert_entero_incorrect; data_hilbert_entero_incorrect{1, i}{1, j}];
   end

   subj_phase_entero_incorrect = [subj_phase_entero_incorrect; abs(mean(exp(1i*angle(hilbert_entero_incorrect)),1))];
   hilbert_entero_incorrect = [];

end

% Baseline correction (-0.5 0)

mean_baseline_entero_correct = zeros(nsubj, 1);

for i = 1:nsubj
    mean_baseline_entero_correct(i) = mean(subj_phase_entero_correct(i, 385:513));
end

subj_phase_entero_norm_correct = subj_phase_entero_correct ./ mean_baseline_entero_correct;

mean_baseline_entero_incorrect = zeros(nsubj, 1);

for i = 1:nsubj
    mean_baseline_entero_incorrect(i) = mean(subj_phase_entero_incorrect(i, 385:513));
end

subj_phase_entero_norm_incorrect = subj_phase_entero_incorrect ./ mean_baseline_entero_incorrect;

ITC_entero_correct = mean(subj_phase_entero_correct);
ITC_entero_incorrect = mean(subj_phase_entero_incorrect);

ITC_entero_norm_correct = mean(subj_phase_entero_norm_correct);
ITC_entero_norm_incorrect = mean(subj_phase_entero_norm_incorrect);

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

[stat] = ft_timelockstatistics(cfg, ITC_entero_correct{:}, ITC_entero_incorrect{:});
