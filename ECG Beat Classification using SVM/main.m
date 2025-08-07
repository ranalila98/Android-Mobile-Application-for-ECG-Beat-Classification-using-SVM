clc;
clearvars;
close all;

%% === CONFIGURATION ===
COM_PORT = "COM14";        % COM port for HC-05
BAUD_RATE = 9600;
RECORD = '220';            % ECG source record for testing
ECG_DURATION = 5;         % seconds
FS = 250; %sampling frequency

% === Connect to Serial Port (HC-05) ===
disp("Connecting to HC-05...");
if ~isempty(instrfind)
    fclose(instrfind); delete(instrfind);
end
bt = serialport(COM_PORT, BAUD_RATE);
configureTerminator(bt, "LF");
flush(bt);
disp("Connected to " + COM_PORT);

% === Load ECG Record ===
dataFolder = fullfile("dataset", RECORD);
load(fullfile(dataFolder, RECORD + "m.mat"));  % loads 'val'
ecg_full = val(1, :);
samples = ECG_DURATION * FS;

% === Train SVM Model ===
% recs_train = ["100", "105", "106", "209"];
recs_train = ["100", "105"];
SVMModel = train_svm_classifier(recs_train);
% === Load or Train SVM Model ===
% if isfile('trained_svm_model.mat')
%     load('trained_svm_model.mat', 'SVMModel');
%     disp("Loaded pre-trained SVM model.");
% else
%     recs_train = ["100", "105", "106", "209"];
%     SVMModel = train_svm_classifier(recs_train);
%     save('trained_svm_model.mat', 'SVMModel');
%     disp(" Trained and saved new SVM model.");
% end


%% === Main Loop ===
while true
    input(' Press Enter to send ECG to phone...');

    % === random segment from test record ===
    start_idx = randi([1, length(ecg_full) - samples]);
    ecg = ecg_full(start_idx:start_idx + samples - 1);

    % === Normalize ECG for 8-bit Transmission ===
    ecg_pos = ecg + abs(min(ecg));
    ecg_scaled = uint8(ecg_pos / (max(ecg_pos) / 255));

    % === Transmit ECG to Phone + plotting ===
    disp("Sending ECG to phone...");
    figure(1); clf;
    h = animatedline('Color', 'b', 'LineWidth', 1.5);
    ylim([0, 255]); xlim([0, length(ecg_scaled)]);
    title('ECG Signal Visualization'); grid on;
    xlabel('Samples'); ylabel('Amplitude');

    for k = 1:12:length(ecg_scaled)-12
        chunk = ecg_scaled(k:k+11);
        write(bt, chunk, "uint8");
        addpoints(h, k:k+11, double(chunk));
        drawnow;
        pause(0.05);
    end
    disp("Transmission complete.");

    % === Wait for Phone App to Send '1' to Trigger Classification ===
    flush(bt);
    decision = "";
    t0 = tic;
    % disp(" Waiting for classification command ('1')...");
    while toc(t0) < 60
        if bt.NumBytesAvailable > 0
            decision = strtrim(readline(bt));
            disp(" Received: " + decision);
            break;
        end
    end

    % === Classification ===
    if isempty(decision)
        disp(" No command received. Restarting...");
        continue;
    end

    if strcmpi(decision, "1")
        disp(" Running classification...");
        [n_abnorm, n_total, y_pred, R_loc, P_loc, Q_loc, S_loc, T_loc] = classify_beats(ecg, SVMModel);

        % === Format Result String ===
        result_str = "";
        for b = 1:length(y_pred)
            if y_pred(b) == 0
                result_str = result_str + "Beat " + b + ": Abnormal -- ";
            else
                result_str = result_str + "Beat " + b + ": Normal -- ";
            end
        end
        result_str = result_str + sprintf("\nSummary: Abnormal Beats: %d / Total Beats: %d", n_abnorm, n_total);

        % === Send to Phone ===
        lines = splitlines(result_str);
        for b = 1:numel(lines)
            writeline(bt, lines{b});
            pause(0.05);
        end

        % === Plot on MATLAB ===
        t = (0:length(ecg)-1)/FS;
        figure(2); clf;
        % ecg = ecg + 120;
        h_ecg = plot(t, ecg, 'k'); hold on;
        h_normal = plot(NaN, NaN, 'go', 'MarkerSize', 8, 'LineWidth', 1.5);     
        h_abnormal = plot(NaN, NaN, 'ro', 'MarkerSize', 8, 'LineWidth', 1.5);   


        for b = 1:length(R_loc)
            if y_pred(b) == 1
                plot(R_loc(b)/FS, ecg(R_loc(b)), 'go', 'MarkerSize', 8, 'LineWidth', 1.5);
            else
                plot(R_loc(b)/FS, ecg(R_loc(b)), 'ro', 'MarkerSize', 8, 'LineWidth', 1.5);
            end
        end
        title('ECG with Beat Classification');
        xlabel('Time (s)'); ylabel('Amplitude');
        % legend('ECG', 'Normal', 'Abnormal');
        legend([h_ecg, h_normal, h_abnormal], {'ECG', 'Normal', 'Abnormal'});
        grid on;
        % disp("Classification and plotting done.");
    else
        disp(" Invalid command. Ignored.");
        writeline(bt, "Invalid or ignored command.");
    end

    pause(2);
end
