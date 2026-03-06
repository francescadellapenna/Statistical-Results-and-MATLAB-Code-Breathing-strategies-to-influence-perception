num_subjects = 41;

filteredData = table();

for subject = 1:num_subjects
    trial_col = (subject - 1) * 3 + 1;
    resp_col = trial_col + 1;
    conf_col = trial_col + 2;
    
    subject_data = data(:, trial_col:conf_col);
    
    subject_data.Properties.VariableNames = {'typeoftrial', 'response', 'confidence'};
    
    condition = zeros(height(subject_data), 1);
    
    for i = 1:height(subject_data)
        if subject_data.typeoftrial(i) == 250 && subject_data.response(i) == 1
            condition(i) = 1; % Hit
        elseif subject_data.typeoftrial(i) == 250 && subject_data.response(i) == 0
            condition(i) = 2; % Miss
        elseif subject_data.typeoftrial(i) == 550 && subject_data.response(i) == 0
            condition(i) = 3; % Correct Rejection
        elseif subject_data.typeoftrial(i) == 550 && subject_data.response(i) == 1
            condition(i) = 4; % False Alarm
        else
            condition(i) = NaN; % NaN for rows with missing data
        end
    end
end
