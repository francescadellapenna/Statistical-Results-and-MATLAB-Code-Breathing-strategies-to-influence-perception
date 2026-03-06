% Respiratory analysis

% import data

resp = EEG.data(3,:);
srate = EEG.srate;
time = (0:length(resp)-1)/srate;

% smooth and standardize

resp_elab = filloutliers(resp, 'linear', 'movmedian', srate);
resp_elab_smooth = smoothdata(resp_elab, 'sgolay', srate);
resp_z = zscore(resp_elab_smooth);

% define parameters

% Grund et al., 2022
min_peak_dist = 2; % in sec
frac_iqr = 0.9;
min_peak_prom = iqr(resp_z) * frac_iqr;

% Power et al., 2020
min_peak_dist = 2; % in sec
min_peak_prom = 0.5;

% find peaks and troughts

[pks, pklocs] = findpeaks (resp_z, 'minpeakdistance', min_peak_dist*srate, 'minpeakprominence', min_peak_prom);
[troughs, trlocs] = findpeaks (-resp_z, 'minpeakdistance', min_peak_dist*srate, 'minpeakprominence', min_peak_prom);

pktr = [pklocs(:), pks(:); trlocs(:), -troughs(:)];
pktrs = sortrows(pktr);

% always begin with a trought (inhalation)

while pktrs(1,2)>0
      pktrs(1,:) = [];
end

% always end with a peak (exhalation)

while pktrs(end,2)<0
      pktrs(end,:) = [];
end

% always alternate peaks and troughts

if pktrs(end,2)>0 && pktrs(end-1,2)>0
         pktrs(end-1,:) = [];
elseif pktrs(end,2)<0 && pktrs(end-1,2)<0
         pktrs(end-1,:) = [];
end

i = length(pktrs);

while i > 1
      if pktrs(i,2)>0 && pktrs(i-1,2)>0
         pktrs(i-1,:) = [];
         i = i+1;
      end
      if pktrs(i,2)<0 && pktrs(i-1,2)<0
         pktrs(i-1,:) = [];
         i = i+1;
      end
      i = i-1;
end

% check

for i = 2:length(pktrs)
    if pktrs(i,2)>0 && pktrs(i-1,2)>0
       disp (EEG.setname), disp 'has 2 peaks!'
    elseif pktrs(i,2)<0 && pktrs(i-1,2)<0
       disp (EEG.setname), disp 'has 2 troughts!'
    end
end

% define respiratory cycles

respiration = [];
respiration(:,1) = pktrs(1:2:end,1);                % inhale onset
respiration(:,3) = pktrs(2:2:end,1);                % exhale onset
respiration(:,2) = respiration(:,3)-1;              % inhale offset
respiration(1:end-1,4) = respiration(2:end,1)-1;    % exhale offset
respiration(end,4) = length(resp)-1;
respiration = respiration/srate; % in sec

% calculate respiratory parameters

average_inhale_duration = mean(respiration(:, 2)) - mean(respiration(:, 1));
average_exhale_duration = mean(respiration(:, 4)) - mean(respiration(:, 3));
average_breath_duration = average_inhale_duration + average_exhale_duration;
breath_frequency = 60 / average_breath_duration;
IE_ratio = average_inhale_duration / average_exhale_duration;
