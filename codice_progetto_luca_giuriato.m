%% 

clc;
close all;
clear all;
%%
tries=15;
sc_stp=2;
sc_st=22;
filename_comp='conscmu_law.wav';
filename_pred='consc40db.wav';


%2 channel files to mono channel
[z,Fs]=audioread("consciousness-talking-vocal-loop-spoken.wav");
% b=(z(:,1)+z(:,2))/2; uncomment this end comment the following line if you
% want only a 20 seconds segment of the tracks
% y=b(1*Fs:22*Fs);
y=(z(:,1)+z(:,2))/2;
%%
%sound(y,Fs);
%% 


%%
w_start=400;
w_step=100;
win_s=1200;
j=1;
M=256;
indexes=zeros(size(y));
n_sizes=10;
SNRS=zeros(tries,n_sizes);
best_SNR=zeros(n_sizes,1);
best_deltas=zeros(n_sizes,1);

Times=zeros(n_sizes,1);

%% 

% finding parameters for prediction using variance
% T_start=tic;
% y_q=zeros(size(y));
% for s_size=1:n_sizes
%     win_s=w_start+w_step*s_size;
%     tic
%     for in=1:tries
%         d=sc_st+in*sc_stp;
%         sigma=zeros(ceil(size(y)/win_s)); 
%         delta=zeros(ceil(size(y)/win_s));
% 
% 
%         for j=1:size(sigma)
%             if j*win_s<size(y,1)
%                 w=y((j-1)*win_s+1:j*win_s);
%                 disp(size(w))
% 
%                 vr=sum(w.^2)/win_s;
% 
%                 %delta(j)=max([1e-09,sigma(j)/(1.5*d)]);
%                 delta(j)=vr/d;
%                 partition=-(M-2)*delta(j)/2:delta(j):(M-2)*delta(j)/2;
%                 codebook=-(M-1)*delta(j)/2:delta(j):(M-1)*delta(j)/2;
%                 [indexes,quantized]=quantiz(w,partition,codebook);
%                 y_q((j-1)*win_s+1:j*win_s)= quantized;
% 
%             else
%                 w=y((j-1)*win_s+1:size(y));
%                 w_s=size(y,1)-(j-1)*win_s
%                 vr=sum(w.^2)/w_s;
% 
%                 delta(j)=vr/d;
%                 partition=-(M-2)*delta(j)/2:delta(j):(M-2)*delta(j)/2;
%                 codebook=-(M-1)*delta(j)/2:delta(j):(M-1)*delta(j)/2;
%                 [indexes,quantized]=quantiz(w,partition,codebook);
%                 y_q((j-1)*win_s+1:size(y))=quantized;
% 
%              end
% 
% 
% 
%              j=j+1;
%         end
%     Times(s_size)=toc;
%     P_y=sum(y.^2)/size(y,1);
%     P_q=sum((y-y_q).^2)/size(y,1);
%     SNR=10*log10(P_y/P_q);
%     SNRS(in,s_size)=SNR;
% 
%     end
% [best_SNR(s_size),curr_delta]=max(SNRS(:,s_size));
% best_deltas(s_size)=1/(curr_delta*1.5);
% 
% end
% T_stop=toc(T_start);
% T_average=mean(Times);

%  finding parameters for prediction using std deviation
T_start=tic;
y_q=zeros(size(y));
for s_size=1:n_sizes
    win_s=w_start+w_step*s_size;
    tic
    for in=1:tries
        d=sc_st+sc_stp*in;
        %d=(in);
        sigma=zeros(ceil(size(y)/win_s)); 
        delta=zeros(ceil(size(y)/win_s));


        for j=1:size(sigma)
            if j*win_s<=size(y,1)
                w=y((j-1)*win_s+1:j*win_s);
                disp(size(w))

                vr=sqrt(sum(w.^2)/win_s);
                sigma(j)=vr;

                delta(j)=max([1e-09,vr/(d)]);
                partition=-(M-2)*delta(j)/2:delta(j):(M-2)*delta(j)/2;
                codebook=-(M-1)*delta(j)/2:delta(j):(M-1)*delta(j)/2;
                [indexes,quantized]=quantiz(w,partition,codebook);
                y_q((j-1)*win_s+1:j*win_s)= quantized;

            else
                w=y((j-1)*win_s+1:size(y,1));
                w_s=size(y,1)-(j-1)*win_s
                vr=sqrt(sum(w.^2)/w_s);
                delta(j)=max([1e-09,vr/(d)]);
                partition=-(M-2)*delta(j)/2:delta(j):(M-2)*delta(j)/2;
                codebook=-(M-1)*delta(j)/2:delta(j):(M-1)*delta(j)/2;
                [indexes,quantized]=quantiz(w,partition,codebook);
                y_q((j-1)*win_s+1:size(y))=quantized;

             end



             j=j+1;
         end
    Times(s_size)=toc;
    P_y=sum(y.^2)/size(y,1);
    P_q=sum((y-y_q).^2)/size(y,1);
    SNR=10*log10(P_y/P_q);
    SNRS(in,s_size)=SNR;

    end
[best_SNR(s_size),curr_delta]=max(SNRS(:,s_size));
best_deltas(s_size)=1/(curr_delta*1.5);

end
T_stop=toc(T_start);
T_average=mean(Times);
sig=mean(sigma);
 %% 
% %sound(y,Fs);
% %pause(15);
% %sound(y_q(:,11),Fs);
% %% 
% 

%% 

% quantizing with best paramiters std deviation
[value,column] = max(max(SNRS));
[~,row] = max(SNRS(:,column));
%row=8; use this two rows if you want to select a specific SNR, see the
%various SNRS in the curves from the matrix obtained during optimization in
%the previous step
%column=9;
win_s=(w_start+column*w_step);
n_iter=ceil(size(y)/win_s);
d=sc_st+sc_stp*row;



q=zeros(size(y));
tic
for j=1:n_iter
    if j*win_s<size(y,1)
        w=y((j-1)*win_s+1:j*win_s);
        disp(size(w))

        vr=sqrt(sum(w.^2)/win_s);
        delta(j)=max([1e-09,vr/d]);
        
        partition=-(M-2)*delta(j)/2:delta(j):(M-2)*delta(j)/2;
        codebook=-(M-1)*delta(j)/2:delta(j):(M-1)*delta(j)/2;
        [indexes,quantized]=quantiz(w,partition,codebook);
        q((j-1)*win_s+1:j*win_s)= quantized;

    else
        w=y((j-1)*win_s+1:size(y,1));
        w_s=size(y,1)-(j-1)*win_s
        vr=sqrt(sum(w.^2)/w_s);
        delta(j)=max([1e-09,vr/d]); 
        partition=-(M-2)*delta(j)/2:delta(j):(M-2)*delta(j)/2;
        codebook=-(M-1)*delta(j)/2:delta(j):(M-1)*delta(j)/2;
        [indexes,quantized]=quantiz(w,partition,codebook);
        q((j-1)*win_s+1:size(y))=quantized;

    end



j=j+1;
end
T_one=toc
P_y=sum(y.^2)/size(y,1);
P_q=sum((y-q).^2)/size(y,1);
SNR_pred=10*log10(P_y/P_q);

audiowrite(filename_pred,q,Fs)
%%

% quantization with best parameters variance
% [value,column] = max(max(SNRS));
% [~,row] = max(SNRS(:,column));
% win_s=(w_start+column*w_step);
% n_iter=ceil(size(y)/win_s);
% d=sc_st+sc_stp*row;
% 
% 
% q=zeros(size(y));
% tic
% for j=1:n_iter
%     if j*win_s<size(y,1)
%         w=y((j-1)*win_s+1:j*win_s);
%         disp(size(w))
% 
%         vr=sum(w.^2)/win_s;
% 
%         %delta(j)=max([1e-09,vr/d]);
%         delta(j)=vr/d;
%         partition=-(M-2)*delta(j)/2:delta(j):(M-2)*delta(j)/2;
%         codebook=-(M-1)*delta(j)/2:delta(j):(M-1)*delta(j)/2;
%         [indexes,quantized]=quantiz(w,partition,codebook);
%         q((j-1)*win_s+1:j*win_s)= quantized;
% 
%     else
%         w=y((j-1)*win_s+1:size(y,1));
%         w_s=size(y,1)-(j-1)*win_s
%         vr=sum(w.^2)/w_s;
% 
%         delta(j)=max([1e-09,vr/d]);
%         %delta(j)=vr/d;
%         partition=-(M-2)*delta(j)/2:delta(j):(M-2)*delta(j)/2;
%         codebook=-(M-1)*delta(j)/2:delta(j):(M-1)*delta(j)/2;
%         [indexes,quantized]=quantiz(w,partition,codebook);
%         q((j-1)*win_s+1:size(y))=quantized;
% 
%     end
% 
% 
% 
% j=j+1;
% end
% T_one=toc
% P_y=sum(y.^2)/size(y,1);
% P_q=sum((y-q).^2)/size(y,1);
% SNR_pred=10*log10(P_y/P_q);
% filename='pred.wav';
% audiowrite(filename_pred,q,Fs)
%%


%%
%plotting curves and histograms
close all;
% x=1:size(y,1);
figure(1);
histogram(q,256);
hold on;
histogram(y,256);
hold off;
legend('true histogram', 'predictive histogram', 'Location','northeast');
% figure(2);
% a=30000;
% b=31000;
% plot(x(a:b),y(a:b),'ro-',x(a:b),y_q(a:b,n_sizes,tries), 'kx') ;
% legend('y', 'y_q', 'Location','southeast');

figure(3);
d=sc_st+sc_stp:sc_stp:sc_st+sc_stp*(tries);
plot(d,SNRS(:,1),'rx-',d,SNRS(:,2),'gx-',d,SNRS(:,3),'bx-',d,SNRS(:,4),'cx-',d,SNRS(:,5),'mx-',d,SNRS(:,6),'yx-',d,SNRS(:,7),'kx-',d,SNRS(:,8),'go-',d,SNRS(:,9),'ro-',d,SNRS(:,10),'bo-')
leg=w_start+w_step:w_step:w_start+n_sizes*w_step;
xlabel('delta dividing factor');
ylabel('Signal to noise ratio(SNR)')
legend(sprintf('%i smpls',leg(1)),sprintf('%i smpls',leg(2)),sprintf('%i smpls',leg(3)),sprintf('%i smpls',leg(4)), sprintf('%i smpls',leg(5)), sprintf('%i smpls',leg(6)), sprintf('%i smpls',leg(7)),sprintf('%i smpls',leg(8)),sprintf('%i smpls',leg(9)),sprintf('%i smpls',leg(10)));

% fig=figure(4);
% ax = axes(fig); 
% ax.LineStyleOrderIndex = ax.LineStyleOrderIndex; 
% ax.LineStyleOrder = {'-o','-+','-*','-x','-s','-d','-v','->','-h','-^'};
% ax.ColorOrder = [1 0 0; 0 1 0; 0 0 1; 0 1 1; 1 0 1];
% xlabel('Best delta');
% ylabel('Best Signal to noise ratio(SNR)')
% hold(ax,'on')


% for i=1:size(best_SNR,1)
% axis([min(best_deltas) max(best_deltas) min(best_SNR) max(best_SNR)])
% plot(best_deltas(i),best_SNR(i),'DisplayName', sprintf('%i smpls', leg(i)) );

% end
 legend(sprintf('%i smpls',leg(1)),sprintf('%i smpls',leg(2)),sprintf('%i smpls',leg(3)),sprintf('%i smpls',leg(4)), sprintf('%i smpls',leg(5)), sprintf('%i smpls',leg(6)), sprintf('%i smpls',leg(7)),sprintf('%i smpls',leg(8)),sprintf('%i smpls',leg(9)),sprintf('%i smpls',leg(10)));





 %sound(y_q(:,1,1),Fs);

%% 
%companded quantization
M=256;
tic
%compressed = compand(y,87.6,max(y),'A/compressor');
compressed = compand(y,255,max(y),'mu/compressor');
range=max(compressed)-min(compressed);
delta=range/(M-1);

partition=min(compressed)+delta/2:delta:max(compressed)-delta/2;

codebook=min(compressed):delta:max(compressed);
[indxs,qntz]=quantiz(compressed,partition,codebook);
%expanded=compand(qntz,87.6,max(y),'A/expander');
expanded=compand(qntz,255,max(y),'mu/expander');
T_Pand=toc;

figure(5);
histogram(y,256);
hold on;
histogram(expanded.',256);
hold off;
legend('true histogram', 'companded histogram', 'Location','northeast');
P_y=sum(y.^2)/size(y,1);
expanded=expanded.';
P_q=sum((y-expanded).^2)/size(y,1);
SNR=10*log10(P_y/P_q);
%%
%sound(expanded,Fs);
%%
audiowrite(filename_comp,expanded,Fs);


%% 



%theoretical approah that worked badly
M=256
n_iter=ceil(size(y)/win_s);


q=zeros(size(y));

for j=1:n_iter
    if j*win_s<size(y,1)
        w=y((j-1)*win_s+1:j*win_s);
        disp(size(w))

        vr=(sum(w.^2)/win_s);
        delta=sqrt(vr*2)
        % delta(j)=max([1e-09,vr/d]);
        %delta(j)=sigma(j)/(1.5*d);
        partition=-M*delta/2:delta:M*delta/2;
        codebook=-(M+1)*delta/2:delta:(M+1)*delta/2;
        [indexes,quantized]=quantiz(w,partition,codebook);
        q((j-1)*win_s+1:j*win_s)= quantized;

    else
        w=y((j-1)*win_s+1:size(y,1));
        w_s=size(y,1)-(j-1)*win_s
        vr=sqrt(2*sum(w.^2)/w_s);

        delta(j)=max([1e-09,vr]);
        %delta(j)=sigma(j)/(1.5*d);
        partition=-(M-2)*delta(j)/2:delta(j):(M-2)*delta(j)/2;
        codebook=-(M-1)*delta(j)/2:delta(j):(M-1)*delta(j)/2;
        [indexes,quantized]=quantiz(w,partition,codebook);
        q((j-1)*win_s+1:size(y))=quantized;

    end



j=j+1;
end

P_y=sum(y.^2)/size(y,1);
P_q=sum((y-q).^2)/size(y,1);
SNR_pred=10*log10(P_y/P_q);

audiowrite('theory.wav',q,Fs)
%sound(q,Fs)