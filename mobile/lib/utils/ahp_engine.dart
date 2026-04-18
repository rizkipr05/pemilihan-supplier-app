

class AHPEngine {
  /// Random Index (RI) table for AHP
  static const List<double> randomIndexes = [
    0.0, 0.0, 0.58, 0.90, 1.12, 1.24, 1.32, 1.41, 1.45, 1.49
  ];

  /// Calculates weights from a pairwise comparison matrix
  static Map<String, dynamic> calculateWeights(List<List<double>> matrix) {
    int n = matrix.length;
    
    // 1. Sum columns
    List<double> colSums = List.filled(n, 0.0);
    for (int j = 0; j < n; j++) {
      for (int i = 0; i < n; i++) {
        colSums[j] += matrix[i][j];
      }
    }

    // 2. Normalize matrix
    List<List<double>> normalizedMatrix = List.generate(n, (_) => List.filled(n, 0.0));
    for (int i = 0; i < n; i++) {
      for (int j = 0; j < n; j++) {
        normalizedMatrix[i][j] = matrix[i][j] / colSums[j];
      }
    }

    // 3. Average rows (Eigenvector / Weights)
    List<double> weights = List.filled(n, 0.0);
    for (int i = 0; i < n; i++) {
      double sum = 0;
      for (int j = 0; j < n; j++) {
        sum += normalizedMatrix[i][j];
      }
      weights[i] = sum / n;
    }

    // 4. Checking Consistency
    // Consistent Vector
    List<double> consistentVector = List.filled(n, 0.0);
    for (int i = 0; i < n; i++) {
      for (int j = 0; j < n; j++) {
        consistentVector[i] += matrix[i][j] * weights[j];
      }
    }

    // Lambda Max
    double lambdaMax = 0;
    for (int i = 0; i < n; i++) {
      lambdaMax += consistentVector[i] / (weights[i] * n);
    }

    // CI and CR
    double ci = (lambdaMax - n) / (n - 1);
    double ri = n <= randomIndexes.length ? randomIndexes[n - 1] : 1.49;
    double cr = ri == 0 ? 0 : ci / ri;

    return {
      'weights': weights,
      'cr': cr,
      'is_consistent': cr < 0.1
    };
  }

  /// Composite Priority (Final Ranking)
  /// criteriaWeights: weights of each criterion
  /// supplierWeightsPerCriterion: matrix [criterionIndex][supplierIndex]
  static List<double> calculateFinalScores(
      List<double> criteriaWeights, 
      List<List<double>> supplierWeightsPerCriterion
  ) {
    int numSuppliers = supplierWeightsPerCriterion[0].length;
    int numCriteria = criteriaWeights.length;
    
    List<double> finalScores = List.filled(numSuppliers, 0.0);
    
    for (int s = 0; s < numSuppliers; s++) {
      for (int c = 0; c < numCriteria; c++) {
        finalScores[s] += criteriaWeights[c] * supplierWeightsPerCriterion[c][s];
      }
    }
    
    return finalScores;
  }
}
