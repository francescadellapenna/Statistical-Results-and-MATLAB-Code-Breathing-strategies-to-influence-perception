% TDT

typeoftrial = categorical(t.typeoftrial);
accuracy = t.Accuracy;
sin_phase_angle = t.sin_phase_angle;
cos_phase_angle = t.cos_phase_angle;
id = categorical(t.ID);
HR = t.HR;

ids =  [1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29 30 31 32];
ids = categorical(ids);
nsub = length(ids);

lmmtbl = table();
subj = [];
typeoftrial_tbl = [];
ph1 = [];
ph2 = [];
accuracy_tbl = [];

subj_list = unique(id);
nsub = numel(subj_list);

for isub = 1:nsub
    tmp = t(t.ID == subj_list(isub), :);

    for iproc = 1:2 % loop over the two conditions, S+ and S-
        tmp2 = tmp(tmp.typeoftrial == iproc, :);


        ntr = height(tmp2);

        subj = [subj; repmat(isub, ntr, 1)];
        typeoftrial_tbl = [typeoftrial_tbl; repmat(iproc, ntr, 1)];

        
        ph1 = [ph1; tmp2.cos_phase_angle];
        ph2 = [ph2; tmp2.sin_phase_angle];

        accuracy_tbl = [accuracy_tbl; tmp2.Accuracy];
    end
end


varnames = {'subj', 'typeoftrial', 'sin', 'cos', 'accuracy', 'HR'};
lmmtbl = table(subj, typeoftrial_tbl, ph2, ph1, accuracy_tbl, HR, 'VariableNames', varnames);

% Model 0
model0 = 'accuracy ~ 1 + typeoftrial + (1|subj)';                                           
lme0 = fitglme(lmmtbl,model0)

% Model 1
model1 = 'accuracy ~ 1 + typeoftrial + sin + cos + (1|subj)';
lme1 = fitglme(lmmtbl, model1)
truebeta = sqrt(lme1.Coefficients(3,2).Estimate^2 + lme1.Coefficients(4,2).Estimate^2 )

% Model 2
model2 = 'accuracy ~ 1 + typeoftrial + HR + (1|subj)';                                           
lme2 = fitglme(lmmtbl,model2)

% Model 3
model3 = 'accuracy ~ 1 + typeoftrial + sin + cos + HR + (1|subj)';                                           
lme3 = fitglme(lmmtbl,model3)
truebeta = sqrt(lme3.Coefficients(3,2).Estimate^2 + lme3.Coefficients(4,2).Estimate^2 )

% Model 4
model4 = 'accuracy ~ 1 + typeoftrial + sin + cos + HR + HR:sin + HR:cos + (1|subj)';                                           
lme4 = fitglme(lmmtbl,model4)
truebeta = sqrt(lme4.Coefficients(3,2).Estimate^2 + lme4.Coefficients(4,2).Estimate^2 )

%% compare LMEMs
resultslmes = compare(lme0, lme1)

%% 
resultslmes = compare(lme0, lme2)

%%
resultslmes = compare(lme2, lme3)

%%
resultslmes = compare(lme1, lme3)

%%
resultslmes = compare(lme3, lme4)

%% HDT

typeoftrial = categorical(t.typeoftrial);
accuracy = t.Accuracy;
sin_phase_angle = t.sin_phase_angle;
cos_phase_angle = t.cos_phase_angle;
id = categorical(t.ID);
HR = t.HR;

ids =  [1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28];
ids = categorical(ids);
nsub = length(ids);

lmmtbl = table();
subj = [];
typeoftrial_tbl = [];
ph1 = [];
ph2 = [];
accuracy_tbl = [];

subj_list = unique(id);
nsub = numel(subj_list);

for isub = 1:nsub
    tmp = t(t.ID == subj_list(isub), :);

    for iproc = 1:2 % loop over the two conditions, S+ and S-
        tmp2 = tmp(tmp.typeoftrial == iproc, :);


        ntr = height(tmp2);

        subj = [subj; repmat(isub, ntr, 1)];
        typeoftrial_tbl = [typeoftrial_tbl; repmat(iproc, ntr, 1)];

        
        ph1 = [ph1; tmp2.cos_phase_angle];
        ph2 = [ph2; tmp2.sin_phase_angle];

        accuracy_tbl = [accuracy_tbl; tmp2.Accuracy];
    end
end


varnames = {'subj', 'typeoftrial', 'sin', 'cos', 'accuracy', 'HR'};
lmmtbl = table(subj, typeoftrial_tbl, ph2, ph1, accuracy_tbl, HR, 'VariableNames', varnames);

% Model 0
model0 = 'accuracy ~ 1 + typeoftrial + (1|subj)';                                           
lme0 = fitglme(lmmtbl,model0)

% Model 1
model1 = 'accuracy ~ 1 + typeoftrial + sin + cos + (1|subj)';
lme1 = fitglme(lmmtbl, model1)
truebeta = sqrt(lme1.Coefficients(3,2).Estimate^2 + lme1.Coefficients(4,2).Estimate^2 )

% Model 2
model2 = 'accuracy ~ 1 + typeoftrial + HR + (1|subj)';                                           
lme2 = fitglme(lmmtbl,model2)

% Model 3
model3 = 'accuracy ~ 1 + typeoftrial + sin + cos + HR + (1|subj)';                                           
lme3 = fitglme(lmmtbl,model3)
truebeta = sqrt(lme3.Coefficients(3,2).Estimate^2 + lme3.Coefficients(4,2).Estimate^2 )

% Model 4
model4 = 'accuracy ~ 1 + typeoftrial + sin + cos + HR + HR:sin + HR:cos + (1|subj)';                                           
lme4 = fitglme(lmmtbl,model4)
truebeta = sqrt(lme4.Coefficients(3,2).Estimate^2 + lme4.Coefficients(4,2).Estimate^2 )

%% compare LMEMs
resultslmes = compare(lme0, lme1)

%% 
resultslmes = compare(lme0, lme2)

%%
resultslmes = compare(lme2, lme3)

%%
resultslmes = compare(lme1, lme3)

%%
resultslmes = compare(lme3, lme4)