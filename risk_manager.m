function risk_manager()
    clc;
    disp('=== Риск-менеджмент трейдинга ===');

    %---------- Ввод исходных данных ----------
    % Дневной лимит убытка в рублях (например 6000)
    dailyLimit = input('Максимальный дневной лимит убытка (руб), например 6000: ');

    % Метод расчёта (отношение), например '1/3'
    % Интерпретация: делим дневной лимит на знаменатель (3 -> 3 сделки)
    ratioStr = input('Метод расчета (например 1/3): ','s');
    [numRatio, denRatio] = parseRatio(ratioStr);

    % Вид комиссии
    disp('Вид комиссии:');
    disp('1) Инвестор (0.3%)');
    disp('2) Трейдер  (0.05%)');
    disp('3) Комфорт  (0.04%)');
    commChoice = input('Выберите тип комиссии (1-3): ');

    switch commChoice
        case 1
            commPercent = 0.3;
            commName = 'Инвестор';
        case 2
            commPercent = 0.05;
            commName = 'Трейдер';
        case 3
            commPercent = 0.04;
            commName = 'Комфорт';
        otherwise
            error('Неверный выбор комиссии.');
    end

    % Сумма депозита
    deposit = input('Сумма депозита (руб): ');

    % Сумма стоп-риска в % на одну сделку (от депозита)
    % Читаем как строку, чтобы поддержать и 0,5 и 0.5
    stopStr = input('Сумма стоп риска в %% на сделку (например 0.5 или 1): ','s');
    stopStr = strrep(stopStr, ',', '.');      % заменяем запятую на точку
    stopPercent = str2double(stopStr);
    if isnan(stopPercent)
        error('Неверный формат процента стоп-риска.');
    end

    % Планируемое количество сделок в день
    planTrades = input('Планируемое количество сделок в день: ');

    %---------- Расчёты риска ----------
    % 1) Дневной лимит задан явно (dailyLimit)
    maxDailyRisk = dailyLimit;

    % 2) Риск на сделку по отношению 1/3: дневной лимит / знаменатель
    riskPerTradeByRatio = maxDailyRisk / denRatio;

    % 3) Риск на сделку по стоп-проценту от депозита
    riskPerTradeByPercent = deposit * stopPercent / 100;

    % 4) Сколько сделок влезает по стоп-проценту в дневной лимит
    maxTradesByPercent = floor(maxDailyRisk / riskPerTradeByPercent);

    % 5) Комиссия (упрощённо от всего депозита)
    commissionPerTrade = deposit * commPercent / 100;
    totalCommissionPlan = commissionPerTrade * planTrades;

    %---------- Вывод результатов ----------
    fprintf('\n=== Результат расчёта риска ===\n');
    fprintf('Дневной лимит убытка: %.2f руб\n', maxDailyRisk);
    fprintf('Метод расчета (отношение): %s\n', ratioStr);
    fprintf('Риск на сделку по отношению (лимит / знаменатель): %.2f руб\n', riskPerTradeByRatio);
    fprintf('Риск на сделку по стопу (%.4f %% от депозита): %.2f руб\n', stopPercent, riskPerTradeByPercent);
    fprintf('Максимальное число сделок по стоп-проценту в дневной лимит: %d\n', maxTradesByPercent);
    fprintf('Тип комиссии: %s (%.4f %%)\n', commName, commPercent);
    fprintf('Оценка комиссии на одну сделку: %.2f руб\n', commissionPerTrade);
    fprintf('Оценка комиссии на все планируемые сделки: %.2f руб\n', totalCommissionPlan);

    %---------- Журнал сделок ----------
    answer = input('\nОткрыть журнал сделок? (1 - да, 0 - нет): ');
    if answer ~= 1
        disp('Работа программы завершена.');
        return;
    end

    % Дата
    dateStr = input('Дата (например 2026-02-08): ','s');

    % Сколько совершено сделок
    nTrades = input('Сколько совершено сделок?: ');

    tickers = cell(nTrades,1);
    profits = zeros(nTrades,1);
    losses  = zeros(nTrades,1);

    for i = 1:nTrades
        fprintf('\n=== Сделка %d ===\n', i);
        tickers{i} = input('Название бумаги: ','s');
        profits(i) = input('Профит (руб, может быть 0): ');
        losses(i)  = input('Убыток (руб, может быть 0): ');
    end

    % Сохранить в журнал (CSV)
    journalFile = 'journal.csv';
    DateCol   = repmat({dateStr}, nTrades, 1);
    TradeNum  = (1:nTrades).';
    T = table(DateCol, TradeNum, tickers, profits, losses, ...
        'VariableNames', {'Date','TradeNum','Ticker','Profit','Loss'});

    if isfile(journalFile)
        writetable(T, journalFile, 'WriteMode','Append');
    else
        writetable(T, journalFile);
    end

    disp(['Данные добавлены в журнал: ', journalFile]);

    %---------- Гистограмма профита ----------
    plotAnswer = input('Построить гистограмму профита по текущему дню? (1 - да, 0 - нет): ');
    if plotAnswer == 1
        figure;
        histogram(profits);
        xlabel('Профит по сделке, руб');
        ylabel('Частота');
        title(['Гистограмма профита за дату ', dateStr]);
        grid on;
    end

    disp('Работа программы завершена.');
end

%----------------------------------------------------------
% Вспомогательная функция разбора строки отношения, например '1/3'
%----------------------------------------------------------
function [num, den] = parseRatio(str)
    parts = split(str, '/');
    if numel(parts) ~= 2
        error('Метод расчета должен быть в формате a/b, например 1/3.');
    end
    num = str2double(strtrim(parts{1}));
    den = str2double(strtrim(parts{2}));
    if isnan(num) || isnan(den) || den == 0
        error('Неверный формат отношения или знаменатель равен 0.');
    end
end
