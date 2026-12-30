function [mae, rmse, pk] = bledy(x, ref)
% Jakub Sedziak
m = ~isnan(x) & ~isnan(ref);
e = x(m) - ref(m);
mae = mean(abs(e));
rmse = sqrt(mean(e.^2));
pk = 100*mean(~isnan(x));
end
