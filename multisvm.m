function [result] = multisvm(TrainingSet,GroupTrain)
u=unique(GroupTrain);
numClasses=length(u);
% result = zeros(length(TestSet(:,1)),1);

%build models
for k=1:numClasses
    %Vectorized statement that binarizes Group
    %where 1 is the current class and 0 is all other classes
    G1vAll=(GroupTrain==u(k));
    models(k) = svmtrain(TrainingSet,G1vAll,'ShowPlot',true);
end
result =models;
