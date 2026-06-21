import 'dart:math' as math;

import 'package:flutter/material.dart';

void main() {
  runApp(const NumericalCoachApp());
}

class NumericalCoachApp extends StatelessWidget {
  const NumericalCoachApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Numerical Methods Coach',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const MainMenuPage(),
    );
  }
}

class MainMenuPage extends StatelessWidget {
  const MainMenuPage({super.key});

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final bool wide = MediaQuery.of(context).size.width >= 850;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Numerical Methods Coach'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const _HeroPanel(),
          const SizedBox(height: 18),
          GridView.count(
            crossAxisCount: wide ? 3 : 1,
            childAspectRatio: wide ? 1.05 : 2.7,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _MenuCard(
                title: 'Adaptive ODE Coach',
                subtitle:
                    'Compare Euler, Heun and RK4, estimate error, and get a method recommendation.',
                icon: Icons.psychology_alt,
                onTap: () => _open(context, const AdaptiveOdeCoachPage()),
              ),
              _MenuCard(
                title: 'Method Library',
                subtitle:
                    'Review formulas, order of accuracy, and when each method is useful.',
                icon: Icons.menu_book,
                onTap: () => _open(context, const MethodLibraryPage()),
              ),
              _MenuCard(
                title: 'FYP Differentiator',
                subtitle:
                    'See how to explain the project as more than a normal calculator.',
                icon: Icons.lightbulb,
                onTap: () => _open(context, const FypDifferentiatorPage()),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroPanel extends StatelessWidget {
  const _HeroPanel();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [scheme.primaryContainer, scheme.secondaryContainer],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'From calculator to learning assistant',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 10),
          Text(
            'This prototype solves a first-order differential equation, '
            'automatically refines the step size, compares accuracy against '
            'computational cost, and explains which method is best for the '
            'student target tolerance.',
            style: TextStyle(fontSize: 16, height: 1.4),
          ),
        ],
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _MenuCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 28,
                child: Icon(icon, size: 30),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(subtitle, style: const TextStyle(height: 1.35)),
            ],
          ),
        ),
      ),
    );
  }
}

class AdaptiveOdeCoachPage extends StatefulWidget {
  const AdaptiveOdeCoachPage({super.key});

  @override
  State<AdaptiveOdeCoachPage> createState() => _AdaptiveOdeCoachPageState();
}

class _AdaptiveOdeCoachPageState extends State<AdaptiveOdeCoachPage> {
  final TextEditingController equationController =
      TextEditingController(text: 'y - x^2 + 1');
  final TextEditingController exactController =
      TextEditingController(text: '(x + 1)^2 - 0.5*exp(x)');
  final TextEditingController x0Controller = TextEditingController(text: '0');
  final TextEditingController y0Controller =
      TextEditingController(text: '0.5');
  final TextEditingController xnController = TextEditingController(text: '2');
  final TextEditingController hController =
      TextEditingController(text: '0.4');
  final TextEditingController toleranceController =
      TextEditingController(text: '0.001');

  List<MethodComparison> comparisons = [];
  MethodComparison? recommendation;
  String insightText =
      'Enter an ODE and press Run Adaptive Coach to get a recommendation.';

  @override
  void dispose() {
    equationController.dispose();
    exactController.dispose();
    x0Controller.dispose();
    y0Controller.dispose();
    xnController.dispose();
    hController.dispose();
    toleranceController.dispose();
    super.dispose();
  }

  void _calculate() {
    try {
      final String equation = equationController.text.trim();
      final String exact = exactController.text.trim();
      final double x0 = parseNumericInput(x0Controller.text);
      final double y0 = parseNumericInput(y0Controller.text);
      final double xn = parseNumericInput(xnController.text);
      final double h = parseNumericInput(hController.text);
      final double tolerance = parseNumericInput(toleranceController.text);

      if (equation.isEmpty) {
        throw const FormatException('The equation f(x,y) cannot be empty.');
      }
      if (xn <= x0) {
        throw const FormatException('Final x must be greater than initial x.');
      }
      if (h <= 0) {
        throw const FormatException('Initial step size h must be positive.');
      }
      if (tolerance <= 0) {
        throw const FormatException('Tolerance must be positive.');
      }

      final solver = AdaptiveOdeSolver(
        equation: equation,
        exactSolution: exact.isEmpty ? null : exact,
        x0: x0,
        y0: y0,
        xn: xn,
        initialStep: h,
        tolerance: tolerance,
      );

      final List<MethodComparison> result = solver.compareAllMethods();
      final MethodComparison selected = solver.recommend(result);

      setState(() {
        comparisons = result;
        recommendation = selected;
        insightText = _buildInsight(selected, tolerance);
      });
    } on FormatException catch (e) {
      _showError(e.message);
    } catch (e) {
      _showError(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  String _buildInsight(MethodComparison selected, double tolerance) {
    if (selected.meetsTolerance) {
      return '${selected.method} is recommended because it reaches the target '
          'tolerance (${formatNumber(tolerance)}) with the lowest computed '
          'function-evaluation cost among the successful methods.';
    }

    return 'No method reached ${formatNumber(tolerance)} within the refinement '
        'limit. The closest result is ${selected.method}; reduce the initial '
        'step size or relax the tolerance.';
  }

  void _loadSampleProblem() {
    setState(() {
      equationController.text = 'y - x^2 + 1';
      exactController.text = '(x + 1)^2 - 0.5*exp(x)';
      x0Controller.text = '0';
      y0Controller.text = '0.5';
      xnController.text = '2';
      hController.text = '0.4';
      toleranceController.text = '0.001';
      comparisons = [];
      recommendation = null;
      insightText =
          'Sample loaded. Run the coach to compare the methods adaptively.';
    });
  }

  void _showError(String message) {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Computation Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Widget _inputField(String label, TextEditingController controller,
      {String? helper}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          helperText: helper,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool wide = MediaQuery.of(context).size.width >= 950;
    final inputPanel = _buildInputPanel();
    final resultPanel = _buildResultPanel();

    return Scaffold(
      appBar: AppBar(title: const Text('Adaptive ODE Coach')),
      body: wide
          ? Row(
              children: [
                SizedBox(width: 430, child: inputPanel),
                Expanded(child: resultPanel),
              ],
            )
          : ListView(
              children: [
                inputPanel,
                resultPanel,
              ],
            ),
    );
  }

  Widget _buildInputPanel() {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          shrinkWrap: true,
          children: [
            const Text(
              'Step 1: Define the problem',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Text(
              'Supported syntax: +, -, *, /, ^, parentheses, x, y, pi, e, '
              'sin, cos, tan, exp, log, sqrt, abs.',
              style: TextStyle(height: 1.35),
            ),
            const SizedBox(height: 16),
            _inputField('dy/dx = f(x,y)', equationController),
            _inputField(
              'Exact solution y(x) optional',
              exactController,
              helper:
                  'If blank, the app estimates error using step halving.',
            ),
            Row(
              children: [
                Expanded(child: _inputField('x0', x0Controller)),
                const SizedBox(width: 10),
                Expanded(child: _inputField('y0', y0Controller)),
              ],
            ),
            Row(
              children: [
                Expanded(child: _inputField('Final x', xnController)),
                const SizedBox(width: 10),
                Expanded(child: _inputField('Initial h', hController)),
              ],
            ),
            _inputField('Target tolerance', toleranceController),
            const SizedBox(height: 4),
            FilledButton.icon(
              onPressed: _calculate,
              icon: const Icon(Icons.auto_awesome),
              label: const Text('Run Adaptive Coach'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _loadSampleProblem,
              icon: const Icon(Icons.restart_alt),
              label: const Text('Load sample problem'),
            ),
            const SizedBox(height: 18),
            const _InfoBox(
              title: 'What makes this different?',
              message:
                  'A normal calculator gives one answer. This coach tests '
                  'several methods, refines the step size automatically, and '
                  'explains the trade-off between accuracy and computation.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultPanel() {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            const Text(
              'Step 2: Recommendation and evidence',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _RecommendationBanner(
              recommendation: recommendation,
              insightText: insightText,
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 280,
              child: OdePathChart(comparisons: comparisons),
            ),
            const SizedBox(height: 16),
            _ComparisonTable(comparisons: comparisons),
            const SizedBox(height: 16),
            const _InfoBox(
              title: 'How to discuss this in your FYP',
              message:
                  'You can describe the app as a decision-support learning '
                  'tool. It does numerical computation, method comparison, '
                  'adaptive refinement, error estimation, and educational '
                  'recommendation in one workflow.',
            ),
          ],
        ),
      ),
    );
  }
}

class _RecommendationBanner extends StatelessWidget {
  final MethodComparison? recommendation;
  final String insightText;

  const _RecommendationBanner({
    required this.recommendation,
    required this.insightText,
  });

  @override
  Widget build(BuildContext context) {
    final MethodComparison? selected = recommendation;
    final bool success = selected?.meetsTolerance ?? false;
    final Color background = success
        ? Colors.green.withOpacity(0.12)
        : Colors.orange.withOpacity(0.14);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: success ? Colors.green.shade300 : Colors.orange.shade300,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            selected == null
                ? 'No recommendation yet'
                : 'Recommended method: ${selected.method}',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(insightText, style: const TextStyle(height: 1.35)),
          if (selected != null) ...[
            const SizedBox(height: 10),
            Text(
              'Final y = ${formatNumber(selected.approximateY)} | '
              'error = ${formatNumber(selected.errorEstimate)} | '
              'evaluations = ${selected.functionEvaluations}',
            ),
          ],
        ],
      ),
    );
  }
}

class _ComparisonTable extends StatelessWidget {
  final List<MethodComparison> comparisons;

  const _ComparisonTable({required this.comparisons});

  @override
  Widget build(BuildContext context) {
    if (comparisons.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text('No comparison table yet.'),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columns: const [
          DataColumn(label: Text('Method')),
          DataColumn(label: Text('h used')),
          DataColumn(label: Text('y(xn)')),
          DataColumn(label: Text('error')),
          DataColumn(label: Text('evals')),
          DataColumn(label: Text('refine')),
          DataColumn(label: Text('status')),
        ],
        rows: comparisons.map((item) {
          return DataRow(
            selected: item.meetsTolerance,
            cells: [
              DataCell(Text(item.method)),
              DataCell(Text(formatNumber(item.stepSize))),
              DataCell(Text(formatNumber(item.approximateY))),
              DataCell(Text(formatNumber(item.errorEstimate))),
              DataCell(Text('${item.functionEvaluations}')),
              DataCell(Text('${item.refinements}')),
              DataCell(Text(item.meetsTolerance ? 'Pass' : 'Try smaller h')),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class OdePathChart extends StatelessWidget {
  final List<MethodComparison> comparisons;

  const OdePathChart({super.key, required this.comparisons});

  @override
  Widget build(BuildContext context) {
    if (comparisons.isEmpty) {
      return const Center(child: Text('Run the coach to view solution paths.'));
    }

    return Column(
      children: [
        Expanded(
          child: CustomPaint(
            painter: OdePathPainter(comparisons),
            child: const SizedBox.expand(),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 14,
          runSpacing: 6,
          children: comparisons.map((item) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: methodColor(item.method),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(width: 5),
                Text(item.method),
              ],
            );
          }).toList(),
        ),
      ],
    );
  }
}

class OdePathPainter extends CustomPainter {
  final List<MethodComparison> comparisons;

  OdePathPainter(this.comparisons);

  @override
  void paint(Canvas canvas, Size size) {
    const double left = 44;
    const double top = 14;
    const double right = 12;
    const double bottom = 32;
    final Rect plot =
        Rect.fromLTRB(left, top, size.width - right, size.height - bottom);

    final points = comparisons.expand((c) => c.path).toList();
    if (points.isEmpty || plot.width <= 0 || plot.height <= 0) {
      return;
    }

    double minX = points.first.x;
    double maxX = points.first.x;
    double minY = points.first.y;
    double maxY = points.first.y;

    for (final p in points) {
      minX = math.min(minX, p.x);
      maxX = math.max(maxX, p.x);
      minY = math.min(minY, p.y);
      maxY = math.max(maxY, p.y);
    }

    if ((maxX - minX).abs() < 1e-12) {
      maxX += 1;
      minX -= 1;
    }
    if ((maxY - minY).abs() < 1e-12) {
      maxY += 1;
      minY -= 1;
    }

    final double yPad = (maxY - minY) * 0.12;
    minY -= yPad;
    maxY += yPad;

    Offset mapPoint(OdePoint point) {
      final double dx = (point.x - minX) / (maxX - minX);
      final double dy = (point.y - minY) / (maxY - minY);
      return Offset(
        plot.left + dx * plot.width,
        plot.bottom - dy * plot.height,
      );
    }

    final Paint gridPaint = Paint()
      ..color = Colors.grey.withOpacity(0.28)
      ..strokeWidth = 1;
    final Paint axisPaint = Paint()
      ..color = Colors.grey.shade700
      ..strokeWidth = 1.2;

    for (int i = 0; i <= 4; i++) {
      final double x = plot.left + plot.width * i / 4;
      final double y = plot.top + plot.height * i / 4;
      canvas.drawLine(Offset(x, plot.top), Offset(x, plot.bottom), gridPaint);
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), gridPaint);
    }

    canvas.drawRect(plot, axisPaint);

    final textPainter = TextPainter(textDirection: TextDirection.ltr);
    void drawLabel(String text, Offset offset) {
      textPainter.text = TextSpan(
        text: text,
        style: const TextStyle(fontSize: 11, color: Colors.black87),
      );
      textPainter.layout();
      textPainter.paint(canvas, offset);
    }

    drawLabel(formatNumber(minX), Offset(plot.left - 4, plot.bottom + 8));
    drawLabel(formatNumber(maxX), Offset(plot.right - 34, plot.bottom + 8));
    drawLabel(formatNumber(minY), Offset(4, plot.bottom - 8));
    drawLabel(formatNumber(maxY), const Offset(4, 4));

    for (final comparison in comparisons) {
      final Paint linePaint = Paint()
        ..color = methodColor(comparison.method)
        ..strokeWidth = comparison.meetsTolerance ? 3 : 2
        ..style = PaintingStyle.stroke;

      final path = Path();
      for (int i = 0; i < comparison.path.length; i++) {
        final offset = mapPoint(comparison.path[i]);
        if (i == 0) {
          path.moveTo(offset.dx, offset.dy);
        } else {
          path.lineTo(offset.dx, offset.dy);
        }
      }
      canvas.drawPath(path, linePaint);

      final Paint dotPaint = Paint()..color = methodColor(comparison.method);
      for (final point in comparison.path) {
        canvas.drawCircle(mapPoint(point), 2.5, dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant OdePathPainter oldDelegate) {
    return oldDelegate.comparisons != comparisons;
  }
}

class MethodLibraryPage extends StatelessWidget {
  const MethodLibraryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Method Library')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          _MethodNote(
            title: 'Euler Method',
            formula: 'y(n+1) = y(n) + h f(x(n), y(n))',
            order: 'First order',
            useCase:
                'Good for introducing the idea of stepping forward, but often '
                'needs a small h to reach useful accuracy.',
          ),
          _MethodNote(
            title: 'Heun Method',
            formula:
                'Predictor: y* = y(n) + h f(x(n), y(n)); Corrector: y(n+1) = y(n) + h/2(k1 + k2)',
            order: 'Second order',
            useCase:
                'Balances simplicity and accuracy. Useful when Euler is too '
                'rough but RK4 feels expensive.',
          ),
          _MethodNote(
            title: 'Runge-Kutta 4 Method',
            formula: 'y(n+1) = y(n) + (k1 + 2k2 + 2k3 + k4) / 6',
            order: 'Fourth order',
            useCase:
                'Usually more accurate per step, but each step evaluates the '
                'function four times.',
          ),
          _MethodNote(
            title: 'Adaptive step-halving idea',
            formula: 'error approx = |y(h/2) - y(h)| / (2^p - 1)',
            order: 'Error estimator',
            useCase:
                'Useful when an exact solution is unavailable. The app uses '
                'the method order p to estimate whether a step size is enough.',
          ),
        ],
      ),
    );
  }
}

class _MethodNote extends StatelessWidget {
  final String title;
  final String formula;
  final String order;
  final String useCase;

  const _MethodNote({
    required this.title,
    required this.formula,
    required this.order,
    required this.useCase,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text('Formula: $formula'),
            Text('Accuracy: $order'),
            const SizedBox(height: 8),
            Text(useCase, style: const TextStyle(height: 1.35)),
          ],
        ),
      ),
    );
  }
}

class FypDifferentiatorPage extends StatelessWidget {
  const FypDifferentiatorPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('FYP Differentiator')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          _InfoBox(
            title: 'Problem with ordinary calculators',
            message:
                'Most apps only ask for input and display a numerical answer. '
                'They rarely explain whether the chosen method is efficient, '
                'accurate enough, or suitable for a student target tolerance.',
          ),
          SizedBox(height: 12),
          _InfoBox(
            title: 'Your stronger project angle',
            message:
                'Present this as an intelligent numerical-method learning '
                'assistant. It recommends a method, estimates error even when '
                'the exact answer is unknown, and connects the calculation to '
                'method theory.',
          ),
          SizedBox(height: 12),
          _InfoBox(
            title: 'Possible report objectives',
            message:
                '1. Implement Euler, Heun and RK4 solvers.\n'
                '2. Compare accuracy and function-evaluation cost.\n'
                '3. Apply adaptive step-size refinement.\n'
                '4. Generate a learning recommendation for students.\n'
                '5. Visualize solution paths and computation evidence.',
          ),
          SizedBox(height: 12),
          _InfoBox(
            title: 'Future extensions',
            message:
                'Add quizzes after each calculation, export PDF reports, '
                'store student attempts, or add more methods such as Adams-'
                'Bashforth and predictor-corrector schemes.',
          ),
        ],
      ),
    );
  }
}

class _InfoBox extends StatelessWidget {
  final String title;
  final String message;

  const _InfoBox({required this.title, required this.message});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceVariant,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(message, style: const TextStyle(height: 1.38)),
        ],
      ),
    );
  }
}

class AdaptiveOdeSolver {
  final String equation;
  final String? exactSolution;
  final double x0;
  final double y0;
  final double xn;
  final double initialStep;
  final double tolerance;

  AdaptiveOdeSolver({
    required this.equation,
    required this.exactSolution,
    required this.x0,
    required this.y0,
    required this.xn,
    required this.initialStep,
    required this.tolerance,
  });

  List<MethodComparison> compareAllMethods() {
    return [
      _adaptiveRun(const MethodDefinition('Euler', 1)),
      _adaptiveRun(const MethodDefinition('Heun', 2)),
      _adaptiveRun(const MethodDefinition('RK4', 4)),
    ];
  }

  MethodComparison recommend(List<MethodComparison> results) {
    final passing = results.where((item) => item.meetsTolerance).toList()
      ..sort((a, b) {
        final byCost = a.functionEvaluations.compareTo(b.functionEvaluations);
        if (byCost != 0) return byCost;
        return a.errorEstimate.compareTo(b.errorEstimate);
      });

    if (passing.isNotEmpty) {
      return passing.first;
    }

    final fallback = [...results]
      ..sort((a, b) => a.errorEstimate.compareTo(b.errorEstimate));
    return fallback.first;
  }

  MethodComparison _adaptiveRun(MethodDefinition method) {
    double h = initialStep;
    int totalEvaluations = 0;
    OdeRun fineRun = _solve(method, h / 2);
    double errorEstimate = double.infinity;
    int refinement = 0;

    for (refinement = 0; refinement <= 6; refinement++) {
      final OdeRun coarseRun = _solve(method, h);
      fineRun = _solve(method, h / 2);
      totalEvaluations += coarseRun.functionEvaluations;
      totalEvaluations += fineRun.functionEvaluations;

      errorEstimate = _estimateError(
        method: method,
        coarseY: coarseRun.finalY,
        fineY: fineRun.finalY,
      );

      if (errorEstimate <= tolerance) {
        break;
      }
      h = h / 2;
    }

    return MethodComparison(
      method: method.name,
      order: method.order,
      stepSize: fineRun.effectiveStep,
      approximateY: fineRun.finalY,
      errorEstimate: errorEstimate,
      functionEvaluations: totalEvaluations,
      refinements: refinement,
      steps: fineRun.steps,
      meetsTolerance: errorEstimate <= tolerance,
      usedExact: exactSolution != null && exactSolution!.trim().isNotEmpty,
      path: fineRun.rows,
    );
  }

  double _estimateError({
    required MethodDefinition method,
    required double coarseY,
    required double fineY,
  }) {
    if (exactSolution != null && exactSolution!.trim().isNotEmpty) {
      final double exactY = ExpressionEvaluator(exactSolution!)
          .evaluate({'x': xn, 'pi': math.pi, 'e': math.e});
      return (exactY - fineY).abs();
    }

    final double denominator = math.pow(2, method.order).toDouble() - 1;
    return (fineY - coarseY).abs() / denominator;
  }

  OdeRun _solve(MethodDefinition method, double requestedH) {
    final double length = xn - x0;
    final int steps = math.max(1, (length / requestedH).ceil());
    final double h = length / steps;
    int evaluations = 0;

    double x = x0;
    double y = y0;
    final List<OdePoint> rows = [
      _point(step: 0, x: x, y: y),
    ];

    for (int i = 1; i <= steps; i++) {
      switch (method.name) {
        case 'Euler':
          y = y + h * _f(x, y);
          evaluations += 1;
          break;
        case 'Heun':
          final double k1 = _f(x, y);
          final double predictor = y + h * k1;
          final double k2 = _f(x + h, predictor);
          y = y + (h / 2) * (k1 + k2);
          evaluations += 2;
          break;
        case 'RK4':
          final double k1 = h * _f(x, y);
          final double k2 = h * _f(x + h / 2, y + k1 / 2);
          final double k3 = h * _f(x + h / 2, y + k2 / 2);
          final double k4 = h * _f(x + h, y + k3);
          y = y + (k1 + 2 * k2 + 2 * k3 + k4) / 6;
          evaluations += 4;
          break;
        default:
          throw FormatException('Unknown method ${method.name}.');
      }

      x = i == steps ? xn : x0 + i * h;
      rows.add(_point(step: i, x: x, y: y));
    }

    return OdeRun(
      method: method.name,
      rows: rows,
      effectiveStep: h,
      functionEvaluations: evaluations,
      steps: steps,
    );
  }

  OdePoint _point({required int step, required double x, required double y}) {
    if (exactSolution == null || exactSolution!.trim().isEmpty) {
      return OdePoint(step: step, x: x, y: y);
    }

    final double exact = ExpressionEvaluator(exactSolution!)
        .evaluate({'x': x, 'pi': math.pi, 'e': math.e});
    return OdePoint(step: step, x: x, y: y, exact: exact, error: (exact - y).abs());
  }

  double _f(double x, double y) {
    return ExpressionEvaluator(equation)
        .evaluate({'x': x, 'y': y, 'pi': math.pi, 'e': math.e});
  }
}

class MethodDefinition {
  final String name;
  final int order;

  const MethodDefinition(this.name, this.order);
}

class OdeRun {
  final String method;
  final List<OdePoint> rows;
  final double effectiveStep;
  final int functionEvaluations;
  final int steps;

  OdeRun({
    required this.method,
    required this.rows,
    required this.effectiveStep,
    required this.functionEvaluations,
    required this.steps,
  });

  double get finalY => rows.last.y;
}

class OdePoint {
  final int step;
  final double x;
  final double y;
  final double? exact;
  final double? error;

  const OdePoint({
    required this.step,
    required this.x,
    required this.y,
    this.exact,
    this.error,
  });
}

class MethodComparison {
  final String method;
  final int order;
  final double stepSize;
  final double approximateY;
  final double errorEstimate;
  final int functionEvaluations;
  final int refinements;
  final int steps;
  final bool meetsTolerance;
  final bool usedExact;
  final List<OdePoint> path;

  const MethodComparison({
    required this.method,
    required this.order,
    required this.stepSize,
    required this.approximateY,
    required this.errorEstimate,
    required this.functionEvaluations,
    required this.refinements,
    required this.steps,
    required this.meetsTolerance,
    required this.usedExact,
    required this.path,
  });
}

class ExpressionEvaluator {
  final String source;
  int _index = 0;

  ExpressionEvaluator(String input) : source = input.replaceAll(' ', '');

  double evaluate(Map<String, double> variables) {
    _index = 0;
    final double value = _parseExpression(variables);
    if (_index < source.length) {
      throw FormatException(
        'Unexpected token "${source[_index]}" in expression "$source".',
      );
    }
    if (!value.isFinite) {
      throw const FormatException('Expression produced an invalid value.');
    }
    return value;
  }

  double _parseExpression(Map<String, double> variables) {
    double value = _parseTerm(variables);

    while (_index < source.length) {
      if (_match('+')) {
        value += _parseTerm(variables);
      } else if (_match('-')) {
        value -= _parseTerm(variables);
      } else {
        break;
      }
    }

    return value;
  }

  double _parseTerm(Map<String, double> variables) {
    double value = _parsePower(variables);

    while (_index < source.length) {
      if (_match('*')) {
        value *= _parsePower(variables);
      } else if (_match('/')) {
        value /= _parsePower(variables);
      } else if (_startsImplicitFactor()) {
        value *= _parsePower(variables);
      } else {
        break;
      }
    }

    return value;
  }

  double _parsePower(Map<String, double> variables) {
    double value = _parseUnary(variables);
    if (_match('^')) {
      value = math.pow(value, _parsePower(variables)).toDouble();
    }
    return value;
  }

  double _parseUnary(Map<String, double> variables) {
    if (_match('+')) return _parseUnary(variables);
    if (_match('-')) return -_parseUnary(variables);
    return _parsePrimary(variables);
  }

  double _parsePrimary(Map<String, double> variables) {
    if (_match('(')) {
      final double value = _parseExpression(variables);
      if (!_match(')')) {
        throw const FormatException('Missing closing parenthesis.');
      }
      return value;
    }

    if (_isNumberStart(_peek())) {
      return _parseNumber();
    }

    if (_isIdentifierStart(_peek())) {
      final String identifier = _parseIdentifier().toLowerCase();
      if (_match('(')) {
        final double argument = _parseExpression(variables);
        if (!_match(')')) {
          throw FormatException('Missing closing parenthesis for $identifier.');
        }
        return _applyFunction(identifier, argument);
      }

      if (identifier == 'pi') return math.pi;
      if (identifier == 'e') return math.e;
      final double? value = variables[identifier];
      if (value == null) {
        throw FormatException('Unknown variable or function "$identifier".');
      }
      return value;
    }

    throw FormatException('Expected a number, variable, or parenthesis.');
  }

  bool _startsImplicitFactor() {
    final String? char = _peek();
    if (char == null ||
        char == ')' ||
        char == '+' ||
        char == '-' ||
        char == '/' ||
        char == '*' ||
        char == '^') {
      return false;
    }
    return char == '(' || _isNumberStart(char) || _isIdentifierStart(char);
  }

  double _parseNumber() {
    final int start = _index;
    bool hasExponent = false;

    while (_index < source.length) {
      final String char = source[_index];
      if (_isDigit(char) || char == '.') {
        _index++;
      } else if ((char == 'e' || char == 'E') &&
          !hasExponent &&
          _looksLikeExponent(_index)) {
        hasExponent = true;
        _index++;
        if (_index < source.length &&
            (source[_index] == '+' || source[_index] == '-')) {
          _index++;
        }
      } else {
        break;
      }
    }

    final String token = source.substring(start, _index);
    final double? value = double.tryParse(token);
    if (value == null) {
      throw FormatException('Invalid number "$token".');
    }
    return value;
  }

  String _parseIdentifier() {
    final int start = _index;
    while (_index < source.length) {
      final String char = source[_index];
      if (_isIdentifierStart(char) || _isDigit(char)) {
        _index++;
      } else {
        break;
      }
    }
    return source.substring(start, _index);
  }

  double _applyFunction(String name, double value) {
    switch (name) {
      case 'sin':
        return math.sin(value);
      case 'cos':
        return math.cos(value);
      case 'tan':
        return math.tan(value);
      case 'asin':
        return math.asin(value);
      case 'acos':
        return math.acos(value);
      case 'atan':
        return math.atan(value);
      case 'exp':
        return math.exp(value);
      case 'ln':
      case 'log':
        return math.log(value);
      case 'sqrt':
        return math.sqrt(value);
      case 'abs':
        return value.abs();
      default:
        throw FormatException('Unsupported function "$name".');
    }
  }

  bool _match(String char) {
    if (_index < source.length && source[_index] == char) {
      _index++;
      return true;
    }
    return false;
  }

  String? _peek() {
    if (_index >= source.length) return null;
    return source[_index];
  }

  bool _isNumberStart(String? char) {
    return char != null && (_isDigit(char) || char == '.');
  }

  bool _isIdentifierStart(String? char) {
    if (char == null || char.isEmpty) return false;
    final int unit = char.codeUnitAt(0);
    return (unit >= 65 && unit <= 90) || (unit >= 97 && unit <= 122);
  }

  bool _isDigit(String char) {
    final int unit = char.codeUnitAt(0);
    return unit >= 48 && unit <= 57;
  }

  bool _looksLikeExponent(int exponentIndex) {
    final int nextIndex = exponentIndex + 1;
    if (nextIndex >= source.length) return false;

    final String next = source[nextIndex];
    if (_isDigit(next)) return true;

    if ((next == '+' || next == '-') && nextIndex + 1 < source.length) {
      return _isDigit(source[nextIndex + 1]);
    }

    return false;
  }
}

double parseNumericInput(String input) {
  return ExpressionEvaluator(input).evaluate({'pi': math.pi, 'e': math.e});
}

String formatNumber(double value) {
  if (value == 0) return '0';
  final double absValue = value.abs();
  if (absValue >= 100000 || absValue < 0.0001) {
    return value.toStringAsExponential(4);
  }
  return value.toStringAsFixed(8).replaceFirst(RegExp(r'\.?0+$'), '');
}

Color methodColor(String method) {
  switch (method) {
    case 'Euler':
      return Colors.red.shade600;
    case 'Heun':
      return Colors.green.shade700;
    case 'RK4':
      return Colors.indigo.shade600;
    default:
      return Colors.blueGrey;
  }
}
