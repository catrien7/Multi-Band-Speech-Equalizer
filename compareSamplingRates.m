function compareSamplingRates(finalAudio, fs, audioHalf, FsHalf, audio4x, Fs4x)

    %% Convert Signals to Mono

    if size(finalAudio, 2) > 1
        finalMono = mean(finalAudio, 2);
    else
        finalMono = finalAudio;
    end

    if size(audioHalf, 2) > 1
        halfMono = mean(audioHalf, 2);
    else
        halfMono = audioHalf;
    end

    if size(audio4x, 2) > 1
        fourXMono = mean(audio4x, 2);
    else
        fourXMono = audio4x;
    end

    %% Time Domain Comparison

    t_final = (0:length(finalMono)-1) / fs;
    t_half = (0:length(halfMono)-1) / FsHalf;
    t_4x = (0:length(fourXMono)-1) / Fs4x;

    figure;

    subplot(3,1,1);
    plot(t_final, finalMono);
    title(['Original Sampling Rate: ', num2str(fs), ' Hz']);
    xlabel('Time (seconds)');
    ylabel('Amplitude');
    grid on;
    xlim('tight');

    subplot(3,1,2);
    plot(t_half, halfMono);
    title(['Half Sampling Rate: ', num2str(FsHalf), ' Hz']);
    xlabel('Time (seconds)');
    ylabel('Amplitude');
    grid on;
    xlim('tight');

    subplot(3,1,3);
    plot(t_4x, fourXMono);
    title(['4x Sampling Rate: ', num2str(Fs4x), ' Hz']);
    xlabel('Time (seconds)');
    ylabel('Amplitude');
    grid on;
    xlim('tight');

    sgtitle('Time Domain Comparison');

    %% Frequency Domain Comparison

    signals = {finalMono, halfMono, fourXMono};
    samplingRates = [fs, FsHalf, Fs4x];

    titles = {'Original Sampling Rate', ...
              'Half Sampling Rate', ...
              '4x Sampling Rate'};

    figure;

    for i = 1:3

        signal = signals{i};
        currentFs = samplingRates(i);

        N = length(signal);

        X = fftshift(fft(signal));
        f = linspace(-currentFs/2, currentFs/2, N);

        subplot(3,1,i);

        plot(f, abs(X)/N);

        title([titles{i}, ' (', num2str(currentFs), ' Hz)']);
        xlabel('Frequency (Hz)');
        ylabel('Magnitude');

        xlim([-min(20000,currentFs/2), min(20000,currentFs/2)]);

        grid on;

    end

    sgtitle('Frequency Domain Comparison');

end