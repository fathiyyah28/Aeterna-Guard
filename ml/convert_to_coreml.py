import os
import joblib

def convert():
    base_dir = os.path.dirname(os.path.abspath(__file__))
    model_path = os.path.join(base_dir, "readiness_model.joblib")
    coreml_path = os.path.join(base_dir, "LegacyReadinessClassifier.mlmodel")
    
    if not os.path.exists(model_path):
        print("Model file not found! Training model first...")
        from train_risk_model import train_model
        train_model()
        
    print("Loading scikit-learn model...")
    model = joblib.load(model_path)
    
    print("Converting model to CoreML format...")
    try:
        import coremltools as ct
        
        feature_names = ["asset_coverage", "beneficiary_count", "policy_configured"]
        
        coreml_model = ct.converters.sklearn.convert(
            model,
            input_features=feature_names,
            output_feature_names="readiness_level"
        )
        
        coreml_model.author = "Aeterna Guard Developer"
        coreml_model.license = "MIT"
        coreml_model.short_description = "Evaluates legacy readiness level (Low, Medium, High) based on asset documentation coverage, beneficiary count, and emergency policy status."
        
        coreml_model.save(coreml_path)
        print(f"Successfully converted and saved CoreML model to: {coreml_path}")
        
    except ImportError:
        print("Error: 'coremltools' library is not installed. Please install it using 'pip install coremltools'.")
    except Exception as e:
        print(f"An error occurred during conversion: {e}")

if __name__ == "__main__":
    convert()
