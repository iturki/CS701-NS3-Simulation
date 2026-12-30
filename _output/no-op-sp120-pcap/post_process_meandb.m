
page_screen_output(0);
page_output_immediately(1);

output_file = '_post_process_result_meandb2.txt';
fileID = fopen(output_file, 'w');

% Define the folders to process
folders = {'run1'};

for i = 1:length(folders)
    folder_name = folders{i};
    fprintf('Processing %s...\n', folder_name);

    % Construct paths to the files inside each folder
    dl_rx_file   = fullfile(folder_name, 'DlRlcStats.txt');
    ul_rx_file   = fullfile(folder_name, 'UlRlcStats.txt');
    dl_sinr_file = fullfile(folder_name, 'DlRsrpSinrStats.txt');
    ul_sinr_file = fullfile(folder_name, 'UlSinrStats.txt');

    % 1. DL Throughput (RxBytes is the 10th column)
    fprintf('  Loading DL Throughput...\n'); fflush(stdout);
    DlRxBytes = load(dl_rx_file)(:,10);
    DlAverageThroughputKbps = sum(DlRxBytes) * 8 / 1000 / 50;

    % 2. UL Throughput (RxBytes is the 10th column)
    fprintf('  Loading UL Throughput...\n'); fflush(stdout);
    UlRxBytes = load(ul_rx_file)(:,10);
    UlAverageThroughputKbps = sum(UlRxBytes) * 8 / 1000 / 50;

    % 3. DL SINR (SINR is the 6th column)
    fprintf('  Loading DL SINR...\n'); fflush(stdout);
    DlSinr = load(dl_sinr_file)(:,6);

    % Remove invalid SINR measurements (NaN, zero, and negative)
    DlSinr = DlSinr(~isnan(DlSinr) & DlSinr > 0);

    % Convert individual linear SINR measurements to dB
    DlSinrDb = 10 * log10(DlSinr);

    % Calculate mean and median in dB
    DlAverageSinrDb = mean(DlSinrDb);
    DlMedianSinrDb = median(DlSinrDb);

    % 4. UL SINR (SINR is the 5th column)
    fprintf('  Loading UL SINR...\n'); fflush(stdout);
    UlSinr = load(ul_sinr_file)(:,5);

    % Remove invalid SINR measurements (NaN, zero, and negative)
    UlSinr = UlSinr(~isnan(UlSinr) & UlSinr > 0);

    % Convert individual linear SINR measurements to dB
    UlSinrDb = 10 * log10(UlSinr);

    % Calculate mean and median in dB
    UlAverageSinrDb = mean(UlSinrDb);
    UlMedianSinrDb = median(UlSinrDb);

    % Save results inside the respective run folder
    fprintf('  Saving results...\n'); fflush(stdout);

    fprintf(fileID, "=== Simulation Metrics Result (%s) ===\n", folder_name);
    fprintf(fileID, "DL Average Throughput: %.2f Kbps\n", DlAverageThroughputKbps);
    fprintf(fileID, "UL Average Throughput: %.2f Kbps\n", UlAverageThroughputKbps);
    fprintf(fileID, "DL Average SINR:       %.2f dB\n", DlAverageSinrDb);
    fprintf(fileID, "DL Median SINR:        %.2f dB\n", DlMedianSinrDb);
    fprintf(fileID, "UL Average SINR:       %.2f dB\n", UlAverageSinrDb);
    fprintf(fileID, "UL Median SINR:        %.2f dB\n", UlMedianSinrDb);
    fprintf(fileID, "DL SINR Samples:       %d\n", length(DlSinr));
    fprintf(fileID, "UL SINR Samples:       %d\n", length(UlSinr));

    fprintf('%s finished!\n', folder_name);
end

fclose(fileID);
fprintf('All runs processed successfully!\n');

