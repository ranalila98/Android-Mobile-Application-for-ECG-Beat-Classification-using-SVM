function ecg = test_ecg_signal(duration, recs_test)
    % Good: load once or use fixed segments
    persistent ecg_pool
    if isempty(ecg_pool)
        ecg_pool = {};  % Load all once
        fs = 250;
        for i = 1:length(recs_test)
            data = load(fullfile("dataset", recs_test(i), recs_test(i) + "m.mat"));
            ecg_pool{end+1} = data.val(1,:);
        end
    end

    fs = 250;
    i = randi(length(ecg_pool));
    ecg_full = ecg_pool{i};
    start_idx = randi(length(ecg_full) - duration*fs);
    ecg = ecg_full(start_idx : start_idx + duration*fs - 1);
end
