% rename events in numeric format

for i = 1:length(EEG.event)

EEG.event(i).type = strrep(EEG.event(i).type, 'chan4', '4');      % cue onset
EEG.event(i).type = strrep(EEG.event(i).type, 'chan5', '5');      % cue offset
EEG.event(i).type = strrep(EEG.event(i).type, 'chan6', '6');      % task onset
EEG.event(i).type = strrep(EEG.event(i).type, 'chan8', '8');      % task offset
EEG.event(i).type = strrep(EEG.event(i).type, 'boundary', '-99');
EEG.event(i).type = strrep(EEG.event(i).type, 'ECG', '88');

end

[~,index] = sortrows([EEG.event.latency].'); EEG.event = EEG.event(index); clear index

%% respiratory analysis

resp = EEG.data(3,:);
srate = EEG.srate;

% smooth and standardize

resp_elab = filloutliers(resp, 'linear', 'movmedian', srate);
resp_elab_smooth = smoothdata(resp_elab, 'sgolay', srate);
resp_z = zscore(resp_elab_smooth);

% define parameters

% Grund et al., 2022
min_peak_dist = 2; % in sec
frac_iqr = 0.3;   % <--- change this parameter
min_peak_prom = iqr(resp_z) * frac_iqr;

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

for i = 1:4

if pktrs(end,2)>0 && pktrs(end-1,2)>0
         pktrs(end-1,:) = [];
elseif pktrs(end,2)<0 && pktrs(end-1,2)<0
         pktrs(end-1,:) = [];
end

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

% define respiratory cycles

respiration = [];
respiration(:,1) = pktrs([1:2:end],1);                % inhale onset
respiration(:,3) = pktrs([2:2:end],1);                % exhale onset
respiration(:,2) = respiration(:,3)-1;                % inhale offset
respiration([1:end-1],4) = respiration([2:end],1)-1;  % exhale offset
respiration(end,4) = length(resp)-1;
respiration = respiration/srate; % in sec

% take data breaks/boundaries into account

event = {EEG.event.type}.';
event = str2double(event);
boundaries_list = find(event == -99);
boundaries = EEG.event(boundaries_list);
boundaries = [boundaries.latency].';
boundaries = boundaries / srate; % in sec

% delete respiratory cycle if crosses boundaries

i = 1;

while i <= length(respiration)
      for k = 1:length(boundaries)
          if respiration(i,1) <= boundaries(k) && boundaries(k) <= respiration(i,4)
             respiration(i,:) = [];
             i = i+1;
             rejected_breaths = rejected_breaths + 1;
          end
      end
      i = i+1;
end

list_event_cell = {EEG.event.type}.';
list_event = str2double(list_event_cell);

position_6 = find (list_event == 6);
latency_6 = EEG.event(position_6);
latency_6 = [latency_6.latency].';
latency_6 = latency_6 / EEG.srate;

for i = 1:length(latency_6)

   for k = 1:length(inhaleexhale)
        
   if inhaleexhale(k,1) < latency_6(i) && latency_6(i) < inhaleexhale(k, 2)
      latency_6(i, 2) = [1]; % 1 = inhale
   end
   
   if inhaleexhale(k,3) < latency_6(i) && latency_6(i) < inhaleexhale(k, 4)
      latency_6(i, 2) = [2]; % 2 = exhale
   end
   
   end

end