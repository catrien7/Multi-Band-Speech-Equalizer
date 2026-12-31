function plot_filter(b,a,order,Fs)

[H,f] = freqz(b,a,8192,Fs);

subplot(2,3,1);
plot(f,20*log10(abs(H)+eps),'LineWidth',1.5);
title('Magnitude Response');
xlabel('Frequency (Hz)');
ylabel('Magnitude (dB)');
grid on;

subplot(2,3,2);
plot(f,angle(H)*180/pi,'LineWidth',1.5);
title('Phase Response');
xlabel('Frequency (Hz)');
ylabel('Phase (degrees)');
grid on;


subplot(2,3,3); %plot impulse response
imp=[1, zeros(1, 99)];
h=filter(b,a,imp);
t=0:99;
stem(t,h,'filled');
title('Impulse response');
xlabel('Sample'); 
ylabel('Amplitude');
grid on;

subplot(2,3,4); %plot step response
step=ones(1,100);    
h=filter(b,a,step);
t=0:99;
stem(t,h,'filled');
title('Step response');
xlabel('Sample'); 
ylabel('Amplitude');
grid on;

subplot(2,3,5);
zplane(b,a);  %plot zeros and poles
title('Zeros and Poles');
grid on;

disp("Filer order");
disp(order);


disp('Numerator coffecients');
disp(b);

disp('denomirator coffecients');
disp(a);