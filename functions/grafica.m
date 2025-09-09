function grafica(varargin)
    % grafica(x1, y1, ..., titolo, xlab, ylab, [legendNames])
    % Esempio: grafica(x1, y1, x2, y2, 'Titolo', 'X', 'Y', {'Curva 1', 'Curva 2'})

    figure;
    n = nargin;

    % Controlla se l'ultimo argomento è una cella di stringhe (nomi delle curve)
    if n >= 6 && iscell(varargin{end}) && all(cellfun(@ischar, varargin{end}))
        legendNames = varargin{end};
        ylab = varargin{end-1};
        xlab = varargin{end-2};
        titolo = varargin{end-3};
        nCurves = (n-4)/2;
        dataEnd = n - 4;
    else
        legendNames = [];
        ylab = varargin{end};
        xlab = varargin{end-1};
        titolo = varargin{end-2};
        nCurves = (n-3)/2;
        dataEnd = n - 3;
    end

    if nCurves < 1 || mod(dataEnd,2) ~= 0
        error('Uso: grafica(x1, y1, x2, y2, ..., titolo, xlab, ylab, [legendNames])');
    end

    hold on;
    for i = 1:nCurves
        x = varargin{2*i-1};
        y = varargin{2*i};
        plot(x, y, 'LineWidth', 1.5);
    end
    hold off;
    grid on;
    title(titolo);
    xlabel(xlab);
    ylabel(ylab);

    if isempty(legendNames)
        legendStrings = arrayfun(@(i) sprintf('Curve %d',i), 1:nCurves, 'UniformOutput', false);
    else
        legendStrings = legendNames;
    end
    legend(legendStrings, 'Location', 'best');
    drawnow;
end