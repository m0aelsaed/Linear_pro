import 'package:flutter/material.dart';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: DynamicRREFCalculator(),
    );
  }
}

class DynamicRREFCalculator extends StatefulWidget {
  @override
  _DynamicRREFCalculatorState createState() => _DynamicRREFCalculatorState();
}

class _DynamicRREFCalculatorState extends State<DynamicRREFCalculator> {
  int rows = 3;
  int cols = 3;
  List<List<TextEditingController>> controllers = [];
  List<List<double>>? resultMatrix;

  final rowController = TextEditingController(text: '3');
  final colController = TextEditingController(text: '3');

  @override
  void initState() {
    super.initState();
    _initControllers(rows, cols);
  }

  void _initControllers(int newRows, int newCols) {
    controllers = List.generate(
      newRows,
      (_) => List.generate(newCols, (_) => TextEditingController()),
    );
  }

  void _updateMatrixSize() {
    int newRows = int.tryParse(rowController.text) ?? rows;
    int newCols = int.tryParse(colController.text) ?? cols;
    setState(() {
      rows = newRows;
      cols = newCols;
      _initControllers(rows, cols);
      resultMatrix = null;
    });
  }

  List<List<double>> _getMatrixInput() {
    return List.generate(
      rows,
      (i) => List.generate(
        cols,
        (j) => double.tryParse(controllers[i][j].text) ?? 0,
      ),
    );
  }

  List<List<double>> rref(List<List<double>> matrix) {
    final rowCount = matrix.length;
    final colCount = matrix[0].length;
    int lead = 0;

    for (int r = 0; r < rowCount; r++) {
      if (lead >= colCount) break;
      int i = r;
      while (matrix[i][lead] == 0) {
        i++;
        if (i == rowCount) {
          i = r;
          lead++;
          if (lead == colCount) return matrix;
        }
      }

      var temp = matrix[r];
      matrix[r] = matrix[i];
      matrix[i] = temp;

      var lv = matrix[r][lead];
      for (int j = 0; j < colCount; j++) {
        matrix[r][j] /= lv;
      }

      for (int i2 = 0; i2 < rowCount; i2++) {
        if (i2 != r) {
          var lv2 = matrix[i2][lead];
          for (int j = 0; j < colCount; j++) {
            matrix[i2][j] -= lv2 * matrix[r][j];
          }
        }
      }
      lead++;
    }

    return matrix;
  }

  Widget _buildMatrixInput() {
    return Column(
      children: List.generate(
        rows,
        (i) => Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            cols,
            (j) => Container(
              width: 50,
              margin: EdgeInsets.all(4),
              child: TextField(
                controller: controllers[i][j],
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: '0',
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResultMatrix() {
    if (resultMatrix == null) return Container();
    return Column(
      children: resultMatrix!.map((row) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: row.map((val) {
            return Container(
              width: 50,
              margin: EdgeInsets.all(4),
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.blueAccent),
              ),
              child: Center(child: Text(val.toStringAsFixed(2))),
            );
          }).toList(),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Dynamic RREF Calculator'), centerTitle: true),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            // Input for number of rows and columns
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Rows: '),
                SizedBox(
                  width: 50,
                  child: TextField(
                    controller: rowController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(border: OutlineInputBorder()),
                  ),
                ),
                SizedBox(width: 20),
                Text('Cols: '),
                SizedBox(
                  width: 50,
                  child: TextField(
                    controller: colController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(border: OutlineInputBorder()),
                  ),
                ),
                SizedBox(width: 20),
                ElevatedButton(
                  onPressed: _updateMatrixSize,
                  child: Text('Update Size'),
                ),
              ],
            ),
            SizedBox(height: 20),
            _buildMatrixInput(),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                var matrix = _getMatrixInput();
                var rrefMatrix = rref(matrix);
                setState(() {
                  resultMatrix = rrefMatrix;
                });
              },
              child: Text('Compute RREF'),
            ),
            SizedBox(height: 20),
            _buildResultMatrix(),
          ],
        ),
      ),
    );
  }
}
