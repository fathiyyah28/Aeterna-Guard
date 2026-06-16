import csv
import random
import os

def generate_dataset(num_records=1000):
    os.makedirs(os.path.dirname(os.path.abspath(__file__)), exist_ok=True)
    csv_path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "legacy_readiness_dataset.csv")
    
    print(f"Generating {num_records} synthetic records for Legacy Readiness Score...")
    
    with open(csv_path, mode='w', newline='') as file:
        writer = csv.writer(file)
        # Header: asset_coverage (0.0-1.0), beneficiary_count (0-5), policy_configured (0 or 1), readiness_level (0: Low, 1: Medium, 2: High)
        writer.writerow(["asset_coverage", "beneficiary_count", "policy_configured", "readiness_level"])
        
        for _ in range(num_records):
            asset_coverage = round(random.uniform(0.0, 1.0), 2)
            beneficiary_count = random.randint(0, 5)
            policy_configured = random.choice([0, 1])
            
            # Determine Readiness Logic
            if beneficiary_count == 0:
                # Critical: No beneficiary means Low Readiness
                readiness = 0 
            elif asset_coverage < 0.4:
                # Poor documentation of assets
                readiness = 0
            elif asset_coverage >= 0.7 and beneficiary_count >= 2 and policy_configured == 1:
                # Excellent setup
                readiness = 2 # High Readiness
            elif asset_coverage >= 0.5 and beneficiary_count >= 1 and policy_configured == 1:
                # Solid setup but room for improvement
                readiness = 1 # Medium Readiness
            else:
                readiness = 0 # Low Readiness
                
            # Inject some noise (5%)
            if random.random() < 0.05:
                readiness = random.choice([0, 1, 2])
                
            writer.writerow([asset_coverage, beneficiary_count, policy_configured, readiness])
            
    print(f"Dataset saved to: {csv_path}")

if __name__ == "__main__":
    generate_dataset()
