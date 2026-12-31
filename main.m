fileName = input('Enter file name with its extention: ', 's');
try
   [original, fs] = audioread(fileName);
catch
    disp('can not read file');
    return;
end

if isempty(original)
    disp('the audio file is empty!');
    return;
end

if fs <= 40000
    error('Sampling frequency must be greater than 40 kHz');
end

NumOfSamples = size(original, 1);
NumOfCh = size(original, 2);

%% Display audio information

disp(['Sampling Frequency = ', num2str(fs)]);
disp(['Number of Samples = ', num2str(NumOfSamples)]);
disp(['Number of Channels = ', num2str(NumOfCh)]);

%% time vector

%t = linspace(0,NumOfSamples/audioFs,audioFs);
t = seconds(0:1/fs:(size(original,1)-1)/fs);

%% Play original audio

sound(original, fs);

%% Plot original audio Spectrum

figure;
p = plot(t, original);
title('Original Audio Signal');
xlabel("Time")
ylabel("Amplitude")
if NumOfCh == 2 
    p(2).Color = [0.8500, 0.3250, 0.0980];
    legend("Channel 1", "Channel 2")
end
xlim("tight")
ylim([-1 1])
grid on;

%% frequency domain plot

X = fftshift(fft(original));
lx = size(X,1);
fx = linspace(-fs/2,fs/2,lx);

figure;
p = plot(fx,abs(X)/lx);
title('Original Audio Spectrum');
xlabel('Frequency (Hz)');
ylabel('Magnitude');
if NumOfCh == 2 
    p(2).Color = [0.8500, 0.3250, 0.0980];
    legend('Channel 1', 'Channel 2');
end
xlim([-20000 20000]); 
grid on;

%%

while true
 mode = input('choose the mode you want: 1-preset mode,2-custom mode');

 switch mode
   case 1
     bandsNum = 8;
     bands = [
    0      200;
    200    500;
    500    1000;
    1000   2000;
    2000   4000;
    4000   6000;
    6000   10000;
    10000  20000
];
     break;

   case 2
     while true
       bandsNum = input('Enter number of bands "maximum 12 minimum 4"');
       if bandsNum > 12 || bandsNum < 4
          disp('number of bands must be maximum 12 minimum 4');
       elseif bandsNum ~= floor(bandsNum)
          disp('number of bands must be integer');
       else
           break;
       end
     end  

     bands = zeros(bandsNum, 2);
     bands(1,1) = 0;

     for i = 1:bandsNum-1
        while true 
         val = input('Enter the starting value of the Frequency band Boundary:');

         if val < 0 || val > 20000
             disp('boundery must be between 0 and 20000');
         elseif val <= bands(i,1)
             disp('Enter a number bigger than the last boundry')
         else    
            bands(i,2) = val;
            bands(i+1,1) = val;
            break;
         end
        end     
     end

     bands(bandsNum,2) = 20000;

     break;

    otherwise 
      disp('Invalid choice enter number 1 or 2');
  end
end

gains = zeros(1,bandsNum);

for i = 1:bandsNum
   gains(i) = input(['Enter band ', num2str(bands(i,1)), ' - ', num2str(bands(i,2)), ' gain in dB: ']);
end

%% Output sampling rate validation

while true
    fsout = input('Enter the output sampling rate:');

    if isscalar(fsout) && isfinite(fsout) && ...
       fsout > 0 && fsout == floor(fsout)
        break;
    else
        disp('Output sampling rate must be a positive integer');
    end
end

%% Filter order validation

while true
    filterOrder = input('Enter the filter order:');

    if isscalar(filterOrder) && isfinite(filterOrder) && ...
       filterOrder >= 1 && filterOrder == floor(filterOrder)
        break;
    else
        disp('Filter order must be a positive integer');
    end
end

while true
    filterType = input('Choose filter type: 1-FIR , 2-IIR , 3-Default: ');

    if filterType == 3
       filterType = 2; 
    end
    
    switch filterType
        case 1
            designMethod = input('Choose window type: 1-Hamming, 2-Hanning, 3-Blackman, 4-Default: ');

            if designMethod == 4
                designMethod = 1; 
            end

            if ismember(designMethod, [1, 2, 3])
                break;
            else
                disp('Invalid window choice');
            end   

        case 2    
            designMethod = input('Choose the filter: 1-Butterworth, 2-Chebyshev TypeI, 3-Chebyshev TypeII, 4-Default: ');

            if designMethod == 4
                designMethod = 1;
            end

            if ismember(designMethod, [1, 2, 3])
                break;
            else
                disp('Invalid filter choice');
            end

        otherwise
            disp('Enter a valid choice');
    end
end

%% Take a copy of the original signal

audio = original;
audioFs = fs;

if NumOfCh == 2
    ch1 = audio(:,1);
    ch2 = audio(:,2);
end

%% Get Bands

bBands = cell(1,bandsNum);
aBands = cell(1,bandsNum);
bandsSignals = cell(1, bandsNum);

for i = 1:bandsNum

    f_low = bands(i,1);
    f_high = bands(i,2);

    [bBands{i}, aBands{i}, order, info] = design_band_filter(f_low, f_high, audioFs, filterType, designMethod, filterOrder);

    figure;
    plot_filter(bBands{i}, aBands{i}, order, audioFs);

    bandsSignals{i} = zeros(size(audio));

    for ch = 1:NumOfCh
        bandsSignals{i}(:,ch) = filter(bBands{i}, aBands{i}, audio(:,ch));
    end
end

%% Multiply Bands by Gains

gainedBands = cell(1, bandsNum);

for i = 1:bandsNum
    G = 10^(gains(i)/20);
    gainedBands{i} = G * bandsSignals{i};
end

%% Combining Frequency Bands

finalAudio = zeros(size(audio));

for k = 1:bandsNum
    finalAudio = finalAudio + gainedBands{k};
end

%% Output Sampling Rate Conversion

% Original Sampling Rate
audioOriginalRate = finalAudio;
FsOriginalRate = fs;

% Output Sampling Rate
outputAudio = resample(finalAudio, fsout, fs);

% Sampling Rate x4
audio4x = resample(finalAudio, 4, 1);
Fs4x = fs * 4;

% Sampling Rate /2
audioHalf = resample(finalAudio, 1, 2);
FsHalf = fs / 2;

%% Signal Comparison

N = NumOfSamples;

%% Time-Domain Analysis

figure;

subplot(2,1,1);
p = plot(t, original);
title('Original Audio Signal');
xlabel('Time (seconds)')
ylabel("Amplitude")

if NumOfCh == 2 
    p(2).Color = [0.8500, 0.3250, 0.0980];
    legend("Channel 1", "Channel 2")
end

xlim("tight")
ylim([-1 1])
grid on;

subplot(2,1,2);
p = plot(t, finalAudio);
title('Equalized Audio');
xlabel('Time (seconds)');
ylabel('Amplitude');

if NumOfCh == 2 
    p(2).Color = [0.8500, 0.3250, 0.0980];
    legend("Channel 1", "Channel 2")
end

xlim("tight")
ylim([-1 1])
grid on;

%% Frequency-Domain Analysis

Y = fftshift(fft(finalAudio));
ly = size(Y,1);
fy = linspace(-fs/2,fs/2,ly);

figure;

subplot(2,1,1);
p = plot(fx,abs(X)/lx);
title('Original Audio Spectrum');
xlabel('Frequency (Hz)');
ylabel('Magnitude');

if NumOfCh == 2 
    p(2).Color = [0.8500, 0.3250, 0.0980];
    legend('Channel 1', 'Channel 2');
end

xlim([-20000 20000]); 
grid on;

subplot(2,1,2);
p = plot(fy,abs(Y)/ly);
title('Equalized Audio Spectrum');
xlabel('Frequency (Hz)');
ylabel('Magnitude');

if NumOfCh == 2 
    p(2).Color = [0.8500, 0.3250, 0.0980];
    legend('Channel 1', 'Channel 2');
end

xlim([-20000 20000]); 
grid on;

%% If stereo convert to mono

if size(original,2) > 1
    originalMono = mean(original,2);
else
    originalMono = original;
end

if size(finalAudio,2) > 1
    finalMono = mean(finalAudio,2);
else
    finalMono = finalAudio;
end

if size(outputAudio,2) > 1
    outputMono = mean(outputAudio,2);
else
    outputMono = outputAudio;
end

%% Power Spectral Density
% using Welch Method

% Welch parameters
windowLength = 512;
window = hamming(windowLength);
noverlap = 256;
nfft = 1024;

% Calculate PSD

[PSD_original, f_original] = pwelch(originalMono, window, noverlap, nfft, fs);

[PSD_final, f_final] = pwelch(outputMono, window, noverlap, nfft, fsout);

% Plotting 

figure;

plot(f_original, 10*log10(PSD_original), 'b', 'LineWidth', 1.2);
hold on;

plot(f_final, 10*log10(PSD_final), 'r', 'LineWidth', 1.2);

grid on;
xlabel('Frequency (Hz)');
ylabel('Power/Frequency (dB/Hz)');
title('Power Spectral Density Before and After Equalization');

legend('Original Audio', 'Equalized Audio');

xlim([0 min(fs,fsout)/2]);

hold off;

%% Spectrogram

figure;

subplot(2, 1, 1);
spectrogram(originalMono,512,256,512,fs, 'yaxis');
title('Original Audio Spectrogram');
ylim([0 20]); 
colorbar;

subplot(2, 1, 2);
spectrogram(outputMono,512,256,512,fsout, 'yaxis');
title('Equalized Audio Spectrogram');
ylim([0 20]);
colorbar;

%% Audio Output

sound(outputAudio, fsout);

%% Save Processed Audio

audiowrite('equalized_output.wav', outputAudio, fsout);
disp('Audio file saved successfully!');

%% Time Vector

t = seconds(0:1/fsout:(size(outputMono,1)-1)/fsout);

%% Plot Processed Audio Signal

figure;
plot(t,outputMono)
title('Processed Audio Signal');
xlabel("Time")
ylabel("Amplitude")
xlim("tight")
ylim([-1 1])
grid on;

%% Frequency Domain Plot

X = fftshift(fft(outputMono));
lx = size(X,1);
fx = linspace(-fsout/2,fsout/2,lx);

figure;
plot(fx,abs(X)/lx);
title('Processed Audio Spectrum');
xlabel('Frequency (Hz)');
ylabel('Magnitude');
xlim([-min(20000,fsout/2) min(20000,fsout/2)]); 
grid on;