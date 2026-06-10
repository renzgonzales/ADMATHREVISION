function gui_calculator()
    % Initialize Main Figure (Reduced height to 7.5 inches for better screen fit)
    fig = figure('Units', 'inches', 'Position', [2, 1, 4.2, 7.5], ...
        'MenuBar', 'none', 'Name', 'Pro Math Solver', ...
        'NumberTitle', 'off', 'Resize', 'off', 'Color', [0.67 0.94 0.82]);

    % --- UI COMPONENTS ---
    uicontrol('Style', 'text', 'String', 'CHOOSE METHOD:', 'Units', 'normalized', ...
        'Position', [0.05 0.96 0.9 0.025], 'FontWeight', 'bold', 'BackgroundColor', [0.67 0.94 0.82]);
    
    method_pop = uicontrol('Style', 'popupmenu', 'Units', 'normalized', ...
        'Position', [0.05 0.91 0.9 0.04], 'FontSize', 10, 'String', ...
        {'Differential Calculus', 'Integral (Indefinite)', 'Definite Integral', 'Laplace Transform', 'Inverse Laplace'}, ...
        'Callback', @toggle_limits);

    uicontrol('Style', 'text', 'String', 'ENTER EQUATION:', 'Units', 'normalized', ...
        'Position', [0.05 0.87 0.9 0.025], 'HorizontalAlignment', 'left', 'BackgroundColor', [0.67 0.94 0.82]);
    
    input_box = uicontrol('Style', 'edit', 'Units', 'normalized', ...
        'Position', [0.05 0.77 0.9 0.09], 'Max', 1, 'FontSize', 12, 'HorizontalAlignment', 'left', 'String', 'x^2-3');

    % Bounds Panel (Compressed slightly)
    limit_panel = uipanel('Visible', 'off', 'Units', 'normalized', ...
        'Position', [0.05 0.64 0.9 0.12], 'BackgroundColor', [0.85 1 0.9], ...
        'Title', 'Integration Bounds', 'FontWeight', 'bold');
    
    uicontrol('Parent', limit_panel, 'Style', 'text', 'String', 'Lower:', 'Units', 'normalized', ...
        'Position', [0.05 0.55 0.3 0.3], 'BackgroundColor', [0.85 1 0.9]);
    lower_box = uicontrol('Parent', limit_panel, 'Style', 'edit', 'Units', 'normalized', ...
        'Position', [0.35 0.55 0.55 0.35], 'String', '0');
    
    uicontrol('Parent', limit_panel, 'Style', 'text', 'String', 'Upper:', 'Units', 'normalized', ...
        'Position', [0.05 0.1 0.3 0.3], 'BackgroundColor', [0.85 1 0.9]);
    upper_box = uicontrol('Parent', limit_panel, 'Style', 'edit', 'Units', 'normalized', ...
        'Position', [0.35 0.1 0.55 0.35], 'String', '1');

    % Math Buttons (Shifted up to close gaps)
    btn_y = 0.59;
    uicontrol('Style', 'pushbutton', 'String', 'n/d', 'Units', 'normalized', ...
        'Position', [0.05 btn_y 0.2 0.04], 'Callback', @(s,e)insert_text('( )/( )'));
    uicontrol('Style', 'pushbutton', 'String', 'sqrt', 'Units', 'normalized', ...
        'Position', [0.27 btn_y 0.2 0.04], 'Callback', @(s,e)insert_text('sqrt( )'));
    uicontrol('Style', 'pushbutton', 'String', 'cbrt', 'Units', 'normalized', ...
        'Position', [0.50 btn_y 0.2 0.04], 'Callback', @(s,e)insert_text('nthroot( , 3)'));
    uicontrol('Style', 'pushbutton', 'String', 'n-root', 'Units', 'normalized', ...
        'Position', [0.73 btn_y 0.2 0.04], 'Callback', @(s,e)insert_text('nthroot( , n)'));

    uicontrol('Style', 'text', 'String', 'ANSWER:', 'Units', 'normalized', ...
        'Position', [0.05 0.55 0.9 0.025], 'HorizontalAlignment', 'left', 'BackgroundColor', [0.67 0.94 0.82]);
    
    output_box = uicontrol('Style', 'edit', 'Units', 'normalized', ...
        'Position', [0.05 0.34 0.9 0.20], 'Max', 5, 'Enable', 'inactive', 'FontSize', 11, ...
        'BackgroundColor', [1 1 1], 'ForegroundColor', [0 0 0.5], 'FontWeight', 'bold');

    % --- ACTION BUTTONS ---
    uicontrol('Style', 'pushbutton', 'String', 'SOLVE CALCULUS', 'Units', 'normalized', ...
        'Position', [0.05 0.25 0.9 0.07], 'BackgroundColor', [0 0.44 0.74], 'ForegroundColor', [1 1 1], ...
        'FontWeight', 'bold', 'FontSize', 12, 'Callback', @calculate_callback);

    uicontrol('Style', 'pushbutton', 'String', 'BISECTION SOLVER', 'Units', 'normalized', ...
        'Position', [0.05 0.17 0.43 0.06], 'BackgroundColor', [0.5 0.2 0.7], 'ForegroundColor', [1 1 1], ...
        'FontWeight', 'bold', 'FontSize', 10, 'Callback', @(s,e) numerical_gui('Bisection'));

    uicontrol('Style', 'pushbutton', 'String', 'SECANT SOLVER', 'Units', 'normalized', ...
        'Position', [0.52 0.17 0.43 0.06], 'BackgroundColor', [0.2 0.5 0.7], 'ForegroundColor', [1 1 1], ...
        'FontWeight', 'bold', 'FontSize', 10, 'Callback', @(s,e) numerical_gui('Secant'));

    % --- CONTINUE PANEL ---
    cont_panel = uipanel('Units', 'normalized', 'Position', [0.03 0.02 0.94 0.11], 'BackgroundColor', [0.85 0.9 1]);
    uicontrol('Parent', cont_panel, 'Style', 'pushbutton', 'String', 'CLEAR', ...
        'Units', 'normalized', 'Position', [0.05 0.2 0.42 0.6], 'BackgroundColor', [0.2 0.7 0.2], ...
        'FontWeight', 'bold', 'Callback', @continue_yes);
    uicontrol('Parent', cont_panel, 'Style', 'pushbutton', 'String', 'EXIT', ...
        'Units', 'normalized', 'Position', [0.53 0.2 0.42 0.6], 'BackgroundColor', [0.8 0.2 0.2], ...
        'FontWeight', 'bold', 'Callback', @(s,e) close(fig));

    % --- LOGIC ---
    function toggle_limits(~, ~)
        if method_pop.Value == 3
            set(limit_panel, 'Visible', 'on');
        else
            set(limit_panel, 'Visible', 'off');
        end
    end

    function insert_text(txt)
        input_box.String = [char(input_box.String), txt];
    end

    function calculate_callback(~, ~)
        try
            raw = strtrim(char(input_box.String));
            if isempty(raw), error('Please enter an equation'); end
            S = sym(raw);
            v = symvar(S);
            if isempty(v), v = sym('x'); end
            
            method = method_pop.Value;
            if method == 1, res = diff(S);
            elseif method == 2, res = [char(int(S)) ' + C'];
            elseif method == 3
                a_v = sym(lower_box.String); b_v = sym(upper_box.String);
                res = int(S, v(1), a_v, b_v);
            elseif method == 4, res = laplace(S);
            else, res = ilaplace(S); end
            output_box.String = char(res);
        catch ME
            output_box.String = ['ERROR: ' ME.message];
        end
    end

    function continue_yes(~, ~)
        input_box.String = ''; output_box.String = '';
    end

    % --- NUMERICAL SOLVER GUI ---
    function numerical_gui(type)
        % Adjusted sub-window size for smaller screens
        sub_fig = uifigure('Name', [type ' Method Solver'], 'Position', [150 150 700 450]);
        ax_plot = uiaxes(sub_fig, 'Position', [280 100 400 320]);
        grid(ax_plot, 'on');

        pnl = uipanel(sub_fig, 'Title', [type ' Inputs'], 'Position', [20 40 230 380]);
        uilabel(pnl, 'Position', [10 330 100 22], 'Text', 'Function f(x):');
        f_in = uieditfield(pnl, 'text', 'Position', [10 310 200 22], 'Value', 'x^3 - x - 2');
        uilabel(pnl, 'Position', [10 270 100 22], 'Text', 'Initial a / x0:');
        a_in = uieditfield(pnl, 'numeric', 'Position', [10 250 80 22], 'Value', 1);
        uilabel(pnl, 'Position', [110 270 100 22], 'Text', 'Initial b / x1:');
        b_in = uieditfield(pnl, 'numeric', 'Position', [110 250 80 22], 'Value', 2);
        uilabel(pnl, 'Position', [10 210 100 22], 'Text', 'Tolerance:');
        t_in = uieditfield(pnl, 'numeric', 'Position', [10 190 100 22], 'Value', 0.001);
        
        res_lbl = uilabel(sub_fig, 'Position', [280 20 400 60], 'Text', 'Result: Ready', 'FontWeight', 'bold');
        
        uibutton(pnl, 'push', 'Text', ['RUN ' upper(type)], 'Position', [10 50 200 40], ...
            'BackgroundColor', [0 0.5 0.3], 'FontColor', 'w', 'ButtonPushedFcn', @(b,e) run_calc());

        function run_calc()
            try
                f = str2func(['@(x) ' f_in.Value]);
                a = a_in.Value; b = b_in.Value; tol = t_in.Value;
                it = 0; max_it = 100;
                
                if strcmp(type, 'Bisection')
                    if f(a)*f(b) >= 0, error('f(a) and f(b) must have opposite signs'); end
                    while (b-a)/2 > tol && it < max_it
                        c = (a+b)/2; it = it + 1;
                        if f(c) == 0, break; elseif f(a)*f(c) < 0, b = c; else, a = c; end
                    end
                else % Secant
                    while abs(b-a) > tol && it < max_it
                        fa = f(a); fb = f(b);
                        if (fb - fa) == 0, break; end
                        c = b - fb*(b-a)/(fb - fa);
                        a = b; b = c; it = it + 1;
                    end
                end
                
                res_lbl.Text = sprintf('Root found: %.6f | Iterations: %d', b, it);
                x_vals = linspace(a_in.Value-1, b_in.Value+1, 100);
                plot(ax_plot, x_vals, arrayfun(f, x_vals), 'LineWidth', 1.5);
                hold(ax_plot, 'on');
                plot(ax_plot, b, f(b), 'ro', 'MarkerSize', 8, 'MarkerFaceColor', 'r');
                hold(ax_plot, 'off');
                title(ax_plot, [type ' Result Visualization']);
            catch ME
                res_lbl.Text = ['Error: ' ME.message];
            end
        end
    end
end