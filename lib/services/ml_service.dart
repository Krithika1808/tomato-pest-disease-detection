import 'package:tflite_flutter/tflite_flutter.dart';
import 'dart:typed_data';
import 'dart:math';
import 'package:image/image.dart' as img;
import '../utils/logger.dart';

class MLService {
  static final MLService _instance = MLService._internal();
  
  late Interpreter _interpreter;
  bool _isInitialized = false;
  Future<void>? _loadingFuture;

  factory MLService() {
    return _instance;
  }

  MLService._internal();

  Future<void> loadModel() {
    if (_isInitialized) {
      AppLogger.info('Model already initialized');
      return Future.value();
    }

    if (_loadingFuture != null) {
      AppLogger.info('Waiting for model initialization');
      return _loadingFuture!;
    }

    _loadingFuture = _loadModelInternal();
    return _loadingFuture!;
  }

  Future<void> _loadModelInternal() async {
    try {
      AppLogger.info('Loading model from: assests/model/tomato_model.tflite');
      _interpreter = await Interpreter.fromAsset(
        'assests/model/tomato_model.tflite',
      );
      
      AppLogger.info('Interpreter created successfully');
      
      final inputShape = _interpreter.getInputTensor(0).shape;
      final outputShape = _interpreter.getOutputTensor(0).shape;
      AppLogger.info('Model input shape: $inputShape');
      AppLogger.info('Model output shape: $outputShape');
      
      _isInitialized = true;
      AppLogger.info('*** TFLite model loaded successfully ***');
    } catch (e) {
      AppLogger.error('Error loading model: $e');
      _isInitialized = false;
      rethrow;
    } finally {
      _loadingFuture = null;
    }
  }

  bool get isInitialized => _isInitialized;

  Future<Map<String, dynamic>> predictFromImage(Uint8List imageBytes) async {
    if (!_isInitialized) {
      throw Exception('Model not initialized. Call loadModel() first.');
    }

    try {
      // Decode image
      final img.Image? image = img.decodeImage(imageBytes);
      if (image == null) {
        throw Exception('Failed to decode image - invalid image format or corrupted image');
      }

      final inputTensor = _interpreter.getInputTensor(0);
      final inputShape = inputTensor.shape;

      if (inputShape.length != 4) {
        throw Exception('Unsupported model input shape: $inputShape');
      }

      final height = inputShape[1];
      final width = inputShape[2];
      final channels = inputShape[3];
      if (channels != 3) {
        throw Exception('Unsupported model input channels: $channels');
      }

      // Resize image to model input size
      final img.Image resized = img.copyResize(
        image,
        width: width,
        height: height,
      );

      // Convert to input tensor
      final List<List<List<List<double>>>> input = _imageToByteList(resized, height, width);

      // Prepare output array
      final outputTensor = _interpreter.getOutputTensor(0);
      final outputShape = outputTensor.shape;
      final predictionCount = outputShape.isEmpty
          ? 1
          : outputShape.fold<int>(1, (count, dimension) => count * dimension);
      List<Object> output = [List<double>.filled(predictionCount, 0.0)];

      // Run inference
      _interpreter.run(input, output);

      // Extract predictions
      final predictions = _flattenOutput(output)
          .take(predictionCount)
          .toList(growable: false);

      if (predictions.isEmpty) {
        throw Exception('Model returned no predictions');
      }

      // Find max prediction
      int maxIndex = 0;
      double maxValue = predictions[0];
      for (int i = 1; i < predictions.length; i++) {
        if (predictions[i] > maxValue) {
          maxValue = predictions[i];
          maxIndex = i;
        }
      }

      // Get disease label and confidence
      final label = _getTopPredictionLabel(maxIndex);
      final normalized = _normalizePredictions(predictions);
      final confidence = (normalized[maxIndex] * 100);

      AppLogger.debug('Final result: $label with ${confidence.toStringAsFixed(1)}%');

      return {
        'disease': label,
        'confidence': confidence,
        'allPredictions': normalized,
      };
    } catch (e) {
      AppLogger.error('Error during inference', e);
      rethrow;
    }
  }

  List<double> _normalizePredictions(List<double> predictions) {
    final sum = predictions.fold<double>(0, (total, value) => total + value);
    final looksLikeProbabilities = sum > 0.99 &&
        sum < 1.01 &&
        predictions.every((value) => value >= 0 && value <= 1);

    if (looksLikeProbabilities) {
      return predictions;
    }

    double maxValue = predictions.reduce(max);
    final exponentials = predictions.map((value) => exp(value - maxValue)).toList();
    final expSum = exponentials.fold<double>(0, (total, value) => total + value);
    return exponentials.map((value) => value / expSum).toList(growable: false);
  }

  String _getTopPredictionLabel(int index) {
    final classLabels = [
      'Tomato Bacterial Spot',
      'Tomato Early Blight',
      'Tomato Late Blight',
      'Tomato Leaf Mold',
      'Tomato Septoria Leaf Spot',
      'Tomato Spider Mites',
      'Tomato Target Spot',
      'Tomato Yellow Leaf Curl Virus',
      'Tomato Mosaic Virus',
      'Healthy Tomato',
    ];
    
    if (index >= 0 && index < classLabels.length) {
      return classLabels[index];
    }
    return classLabels[0];
  }

  List<List<List<List<double>>>> _imageToByteList(
    img.Image image,
    int height,
    int width,
  ) {
    final convertedBytes = <List<List<List<double>>>>[];
    final imageList = <List<List<double>>>[];

    for (int y = 0; y < height; y++) {
      final row = <List<double>>[];
      for (int x = 0; x < width; x++) {
        final pixel = image.getPixelSafe(x, y);
        row.add([
          pixel.r.toDouble() / 255.0,
          pixel.g.toDouble() / 255.0,
          pixel.b.toDouble() / 255.0,
        ]);
      }
      imageList.add(row);
    }
    convertedBytes.add(imageList);
    return convertedBytes;
  }

  List<double> _flattenOutput(List<Object> output) {
    final values = <double>[];

    void flatten(Object? value) {
      if (value is Iterable) {
        for (final item in value) {
          flatten(item);
        }
      } else if (value is num) {
        values.add(value.toDouble());
      }
    }

    flatten(output);
    return values;
  }

  void dispose() {
    if (_isInitialized) {
      try {
        _interpreter.close();
      } catch (e) {
        AppLogger.error('Error closing interpreter', e);
      }
      _isInitialized = false;
    }
  }
}
