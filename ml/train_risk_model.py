import os
import joblib
import numpy as np
from sklearn.model_selection import train_test_split
from sklearn.ensemble import RandomForestClassifier
from sklearn.metrics import classification_report, accuracy_score

def train_model():
    base_dir = os.path.dirname(os.path.abspath(__file__))
    csv_path = os.path.join(base_dir, "legacy_readiness_dataset.csv")
    
    if not os.path.exists(csv_path):
        print("Dataset not found! Generating dataset first...")
        from generate_data import generate_dataset
        generate_dataset()
        
    # Load data
    data = np.genfromtxt(csv_path, delimiter=',', skip_header=1)
    X = data[:, :3] # asset_coverage, beneficiary_count, policy_configured
    y = data[:, 3]  # readiness_level
    
    X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42)
    
    print("Training Random Forest Classifier for Legacy Readiness Score...")
    model = RandomForestClassifier(n_estimators=50, max_depth=5, random_state=42)
    model.fit(X_train, y_train)
    
    # Evaluate
    y_pred = model.predict(X_test)
    accuracy = accuracy_score(y_test, y_pred)
    print(f"\nModel Accuracy: {accuracy * 100:.2f}%")
    print("\nClassification Report:")
    print(classification_report(y_test, y_pred, target_names=["Low Readiness (0)", "Medium Readiness (1)", "High Readiness (2)"]))
    
    # Save model
    model_path = os.path.join(base_dir, "readiness_model.joblib")
    joblib.dump(model, model_path)
    print(f"Model saved to {model_path}")

if __name__ == "__main__":
    train_model()
