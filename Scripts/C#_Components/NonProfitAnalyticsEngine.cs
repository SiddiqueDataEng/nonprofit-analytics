using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Text;
using Microsoft.SqlServer.Dts.Pipeline.Wrapper;
using Microsoft.SqlServer.Dts.Runtime.Wrapper;
using System.ComponentModel;

namespace NonProfit_Analytics.Components
{
    /// <summary>
    /// Advanced NonProfit Analytics Engine for comprehensive donor management, 
    /// program impact analysis, and organizational performance optimization
    /// </summary>
    [DtsPipelineComponent(
        DisplayName = "NonProfit Analytics Engine",
        Description = "Advanced analytics engine for donor segmentation, program impact analysis, and financial performance optimization",
        ComponentType = ComponentType.Transform)]
    public class NonProfitAnalyticsEngine : PipelineComponent
    {
        #region Private Fields
        private string _connectionString;
        private DonorSegmentationEngine _donorEngine;
        private ProgramImpactAnalyzer _programAnalyzer;
        private FinancialPerformanceCalculator _financialCalculator;
        private VolunteerEngagementTracker _volunteerTracker;
        private GrantManagementAnalyzer _grantAnalyzer;
        #endregion

        #region Component Initialization
        public override void ProvideComponentProperties()
        {
            base.ProvideComponentProperties();
            
            ComponentMetaData.Name = "NonProfit Analytics Engine";
            ComponentMetaData.Description = "Comprehensive analytics engine for non-profit organizations";
            ComponentMetaData.Version = 1;
            
            // Remove default input and output
            RemoveAllInputsOutputsAndCustomProperties();
            
            // Add input for donor data
            IDTSInput100 donorInput = ComponentMetaData.InputCollection.New();
            donorInput.Name = "DonorInput";
            donorInput.Description = "Input for donor and donation data";
            
            // Add input for program data
            IDTSInput100 programInput = ComponentMetaData.InputCollection.New();
            programInput.Name = "ProgramInput";
            programInput.Description = "Input for program and service data";
            
            // Add output for analytics results
            IDTSOutput100 analyticsOutput = ComponentMetaData.OutputCollection.New();
            analyticsOutput.Name = "AnalyticsOutput";
            analyticsOutput.Description = "Output for processed analytics data";
            analyticsOutput.SynchronousInputID = 0; // Asynchronous output
            
            // Add custom properties
            AddCustomProperty("ConnectionString", "Database connection string for analytics operations");
            AddCustomProperty("EnableDonorSegmentation", "Enable advanced donor segmentation analysis", true);
            AddCustomProperty("EnableProgramImpact", "Enable program impact measurement", true);
            AddCustomProperty("EnableFinancialAnalytics", "Enable financial performance analytics", true);
            AddCustomProperty("SegmentationThreshold", "Threshold amount for major donor classification", 1000.0);
            AddCustomProperty("ImpactCalculationMethod", "Method for calculating program impact", "Comprehensive");
            
            // Initialize analytics engines
            InitializeAnalyticsEngines();
        }

        private void AddCustomProperty(string name, string description, object defaultValue = null)
        {
            IDTSCustomProperty100 property = ComponentMetaData.CustomPropertyCollection.New();
            property.Name = name;
            property.Description = description;
            if (defaultValue != null)
            {
                if (defaultValue is bool)
                    property.Value = (bool)defaultValue;
                else if (defaultValue is double)
                    property.Value = (double)defaultValue;
                else
                    property.Value = defaultValue.ToString();
            }
        }

        private void InitializeAnalyticsEngines()
        {
            _donorEngine = new DonorSegmentationEngine();
            _programAnalyzer = new ProgramImpactAnalyzer();
            _financialCalculator = new FinancialPerformanceCalculator();
            _volunteerTracker = new VolunteerEngagementTracker();
            _grantAnalyzer = new GrantManagementAnalyzer();
        }
        #endregion

        #region Data Processing
        public override void ProcessInput(int inputID, PipelineBuffer buffer)
        {
            try
            {
                IDTSInput100 input = ComponentMetaData.InputCollection.GetObjectByID(inputID);
                
                while (buffer.NextRow())
                {
                    switch (input.Name)
                    {
                        case "DonorInput":
                            ProcessDonorData(buffer);
                            break;
                        case "ProgramInput":
                            ProcessProgramData(buffer);
                            break;
                    }
                }
                
                if (buffer.EndOfRowset)
                {
                    // Generate final analytics when all data is processed
                    GenerateComprehensiveAnalytics();
                }
            }
            catch (Exception ex)
            {
                ComponentMetaData.FireError(0, ComponentMetaData.Name, 
                    $"Error processing input: {ex.Message}", "", 0, out bool cancel);
                throw;
            }
        }

        private void ProcessDonorData(PipelineBuffer buffer)
        {
            var donorData = new DonorRecord
            {
                DonorID = buffer.GetInt32("DonorID"),
                FirstName = buffer.GetString("FirstName"),
                LastName = buffer.GetString("LastName"),
                OrganizationName = buffer.IsNull("OrganizationName") ? null : buffer.GetString("OrganizationName"),
                Email = buffer.IsNull("Email") ? null : buffer.GetString("Email"),
                TotalLifetimeDonations = buffer.IsNull("TotalLifetimeDonations") ? 0 : buffer.GetDecimal("TotalLifetimeDonations"),
                LastDonationDate = buffer.IsNull("LastDonationDate") ? (DateTime?)null : buffer.GetDateTime("LastDonationDate"),
                DonationFrequency = buffer.IsNull("DonationFrequency") ? null : buffer.GetString("DonationFrequency")
            };

            // Perform donor analytics
            var analytics = _donorEngine.AnalyzeDonor(donorData);
            
            // Store analytics results for output
            StoreAnalyticsResult("Donor", donorData.DonorID, analytics);
        }

        private void ProcessProgramData(PipelineBuffer buffer)
        {
            var programData = new ProgramRecord
            {
                ProgramID = buffer.GetInt32("ProgramID"),
                ProgramName = buffer.GetString("ProgramName"),
                Budget = buffer.IsNull("Budget") ? 0 : buffer.GetDecimal("Budget"),
                ActualSpent = buffer.IsNull("ActualSpent") ? 0 : buffer.GetDecimal("ActualSpent"),
                TargetBeneficiaries = buffer.IsNull("TargetBeneficiaries") ? 0 : buffer.GetInt32("TargetBeneficiaries"),
                ActualBeneficiaries = buffer.IsNull("ActualBeneficiaries") ? 0 : buffer.GetInt32("ActualBeneficiaries"),
                StartDate = buffer.IsNull("StartDate") ? (DateTime?)null : buffer.GetDateTime("StartDate"),
                EndDate = buffer.IsNull("EndDate") ? (DateTime?)null : buffer.GetDateTime("EndDate")
            };

            // Perform program impact analysis
            var impact = _programAnalyzer.AnalyzeProgramImpact(programData);
            
            // Store impact results for output
            StoreAnalyticsResult("Program", programData.ProgramID, impact);
        }

        private void GenerateComprehensiveAnalytics()
        {
            // Generate organizational-level analytics
            var organizationalMetrics = CalculateOrganizationalMetrics();
            var financialPerformance = _financialCalculator.CalculatePerformanceMetrics();
            var volunteerEngagement = _volunteerTracker.CalculateEngagementMetrics();
            var grantEffectiveness = _grantAnalyzer.AnalyzeGrantEffectiveness();
            
            // Store comprehensive results
            StoreComprehensiveResults(organizationalMetrics, financialPerformance, 
                volunteerEngagement, grantEffectiveness);
        }
        #endregion

        #region Analytics Engines

        /// <summary>
        /// Advanced Donor Segmentation and Analytics Engine
        /// </summary>
        public class DonorSegmentationEngine
        {
            public DonorAnalytics AnalyzeDonor(DonorRecord donor)
            {
                var analytics = new DonorAnalytics
                {
                    DonorID = donor.DonorID,
                    AnalysisDate = DateTime.Now
                };

                // Donor Segmentation
                analytics.DonorSegment = ClassifyDonorSegment(donor);
                
                // Lifetime Value Calculation
                analytics.LifetimeValue = CalculateLifetimeValue(donor);
                
                // Churn Risk Assessment
                analytics.ChurnRiskScore = CalculateChurnRisk(donor);
                
                // Engagement Score
                analytics.EngagementScore = CalculateEngagementScore(donor);
                
                // Donation Frequency Analysis
                analytics.DonationFrequency = AnalyzeDonationFrequency(donor);
                
                // Predictive Analytics
                analytics.PredictedNextDonation = PredictNextDonation(donor);

                return analytics;
            }

            private string ClassifyDonorSegment(DonorRecord donor)
            {
                if (donor.TotalLifetimeDonations >= 10000)
                    return "Major Donor";
                else if (donor.TotalLifetimeDonations >= 1000)
                    return "Significant Donor";
                else if (donor.TotalLifetimeDonations >= 100)
                    return "Regular Donor";
                else
                    return "New Donor";
            }

            private decimal CalculateLifetimeValue(DonorRecord donor)
            {
                // Advanced LTV calculation considering donation patterns and retention
                var baseValue = donor.TotalLifetimeDonations;
                var frequencyMultiplier = GetFrequencyMultiplier(donor.DonationFrequency);
                var retentionFactor = CalculateRetentionFactor(donor);
                
                return baseValue * frequencyMultiplier * retentionFactor;
            }

            private decimal GetFrequencyMultiplier(string frequency)
            {
                return frequency?.ToLower() switch
                {
                    "monthly" => 1.5m,
                    "quarterly" => 1.3m,
                    "annually" => 1.1m,
                    "one-time" => 0.8m,
                    _ => 1.0m
                };
            }

            private decimal CalculateRetentionFactor(DonorRecord donor)
            {
                if (donor.LastDonationDate == null) return 0.5m;
                
                var daysSinceLastDonation = (DateTime.Now - donor.LastDonationDate.Value).Days;
                
                return daysSinceLastDonation switch
                {
                    <= 30 => 1.2m,
                    <= 90 => 1.0m,
                    <= 180 => 0.8m,
                    <= 365 => 0.6m,
                    _ => 0.3m
                };
            }

            private decimal CalculateChurnRisk(DonorRecord donor)
            {
                if (donor.LastDonationDate == null) return 0.9m;
                
                var daysSinceLastDonation = (DateTime.Now - donor.LastDonationDate.Value).Days;
                var riskScore = Math.Min(daysSinceLastDonation / 365.0m, 1.0m);
                
                return Math.Round(riskScore, 2);
            }

            private decimal CalculateEngagementScore(DonorRecord donor)
            {
                var score = 0.0m;
                
                // Email engagement
                if (!string.IsNullOrEmpty(donor.Email)) score += 0.2m;
                
                // Donation recency
                if (donor.LastDonationDate.HasValue)
                {
                    var daysSince = (DateTime.Now - donor.LastDonationDate.Value).Days;
                    score += Math.Max(0, (365 - daysSince) / 365.0m * 0.4m);
                }
                
                // Donation frequency
                score += GetFrequencyMultiplier(donor.DonationFrequency) * 0.4m;
                
                return Math.Min(Math.Round(score, 2), 1.0m);
            }

            private decimal AnalyzeDonationFrequency(DonorRecord donor)
            {
                // Calculate average donations per year based on history
                // This would typically query historical data
                return donor.DonationFrequency?.ToLower() switch
                {
                    "monthly" => 12.0m,
                    "quarterly" => 4.0m,
                    "annually" => 1.0m,
                    "one-time" => 0.5m,
                    _ => 2.0m
                };
            }

            private decimal PredictNextDonation(DonorRecord donor)
            {
                // Predictive model for next donation amount
                var baseAmount = donor.TotalLifetimeDonations > 0 ? 
                    donor.TotalLifetimeDonations / Math.Max(1, AnalyzeDonationFrequency(donor)) : 50;
                
                var engagementFactor = CalculateEngagementScore(donor);
                var seasonalFactor = GetSeasonalFactor();
                
                return Math.Round(baseAmount * engagementFactor * seasonalFactor, 2);
            }

            private decimal GetSeasonalFactor()
            {
                var month = DateTime.Now.Month;
                return month switch
                {
                    12 => 1.5m, // December - holiday giving
                    11 => 1.3m, // November - Thanksgiving
                    6 => 1.2m,  // June - mid-year campaigns
                    _ => 1.0m
                };
            }
        }

        /// <summary>
        /// Program Impact Analysis Engine
        /// </summary>
        public class ProgramImpactAnalyzer
        {
            public ProgramImpactMetrics AnalyzeProgramImpact(ProgramRecord program)
            {
                var metrics = new ProgramImpactMetrics
                {
                    ProgramID = program.ProgramID,
                    MetricDate = DateTime.Now
                };

                // Cost Efficiency Analysis
                metrics.CostPerBeneficiary = CalculateCostPerBeneficiary(program);
                
                // Efficiency Ratio
                metrics.EfficiencyRatio = CalculateEfficiencyRatio(program);
                
                // Outcome Score
                metrics.OutcomeScore = CalculateOutcomeScore(program);
                
                // Budget Utilization
                metrics.BudgetUtilization = CalculateBudgetUtilization(program);
                
                // Impact Assessment
                metrics.ImpactDescription = GenerateImpactDescription(program, metrics);

                return metrics;
            }

            private decimal CalculateCostPerBeneficiary(ProgramRecord program)
            {
                if (program.ActualBeneficiaries == 0) return 0;
                return Math.Round(program.ActualSpent / program.ActualBeneficiaries, 2);
            }

            private decimal CalculateEfficiencyRatio(ProgramRecord program)
            {
                if (program.Budget == 0) return 0;
                
                var budgetEfficiency = 1 - Math.Abs(program.ActualSpent - program.Budget) / program.Budget;
                var beneficiaryEfficiency = program.TargetBeneficiaries == 0 ? 1 : 
                    Math.Min(1, (decimal)program.ActualBeneficiaries / program.TargetBeneficiaries);
                
                return Math.Round((budgetEfficiency + beneficiaryEfficiency) / 2, 4);
            }

            private decimal CalculateOutcomeScore(ProgramRecord program)
            {
                var score = 0.0m;
                
                // Budget adherence (40% weight)
                if (program.Budget > 0)
                {
                    var budgetVariance = Math.Abs(program.ActualSpent - program.Budget) / program.Budget;
                    score += Math.Max(0, (1 - budgetVariance) * 0.4m);
                }
                
                // Beneficiary achievement (60% weight)
                if (program.TargetBeneficiaries > 0)
                {
                    var beneficiaryRatio = Math.Min(1, (decimal)program.ActualBeneficiaries / program.TargetBeneficiaries);
                    score += beneficiaryRatio * 0.6m;
                }
                
                return Math.Round(score * 5, 2); // Scale to 0-5
            }

            private decimal CalculateBudgetUtilization(ProgramRecord program)
            {
                if (program.Budget == 0) return 0;
                return Math.Round((program.ActualSpent / program.Budget) * 100, 2);
            }

            private string GenerateImpactDescription(ProgramRecord program, ProgramImpactMetrics metrics)
            {
                var description = new StringBuilder();
                
                description.AppendLine($"Program: {program.ProgramName}");
                description.AppendLine($"Served {program.ActualBeneficiaries:N0} beneficiaries");
                description.AppendLine($"Cost per beneficiary: ${metrics.CostPerBeneficiary:N2}");
                description.AppendLine($"Efficiency ratio: {metrics.EfficiencyRatio:P2}");
                description.AppendLine($"Outcome score: {metrics.OutcomeScore:N2}/5.0");
                
                if (metrics.EfficiencyRatio >= 0.8m)
                    description.AppendLine("Status: High-performing program");
                else if (metrics.EfficiencyRatio >= 0.6m)
                    description.AppendLine("Status: Adequate performance");
                else
                    description.AppendLine("Status: Needs improvement");
                
                return description.ToString();
            }
        }

        /// <summary>
        /// Financial Performance Calculator
        /// </summary>
        public class FinancialPerformanceCalculator
        {
            public FinancialPerformanceMetrics CalculatePerformanceMetrics()
            {
                // This would typically query financial data from the database
                var metrics = new FinancialPerformanceMetrics
                {
                    MetricDate = DateTime.Now,
                    // Sample calculations - would be replaced with actual data queries
                    ProgramExpenseRatio = 0.75m,
                    FundraisingEfficiency = 0.15m,
                    AdministrativeRatio = 0.10m
                };

                return metrics;
            }
        }

        /// <summary>
        /// Volunteer Engagement Tracker
        /// </summary>
        public class VolunteerEngagementTracker
        {
            public VolunteerEngagementMetrics CalculateEngagementMetrics()
            {
                // Sample implementation - would query actual volunteer data
                return new VolunteerEngagementMetrics
                {
                    MetricDate = DateTime.Now,
                    ActiveVolunteers = 150,
                    AverageHoursPerVolunteer = 8.5m,
                    RetentionRate = 0.78m,
                    EngagementScore = 4.2m
                };
            }
        }

        /// <summary>
        /// Grant Management Analyzer
        /// </summary>
        public class GrantManagementAnalyzer
        {
            public GrantEffectivenessMetrics AnalyzeGrantEffectiveness()
            {
                // Sample implementation - would analyze actual grant data
                return new GrantEffectivenessMetrics
                {
                    MetricDate = DateTime.Now,
                    SuccessRate = 0.65m,
                    AverageGrantAmount = 25000m,
                    ComplianceScore = 0.92m,
                    UtilizationRate = 0.88m
                };
            }
        }
        #endregion

        #region Helper Methods
        private OrganizationalMetrics CalculateOrganizationalMetrics()
        {
            return new OrganizationalMetrics
            {
                MetricDate = DateTime.Now,
                OverallEfficiencyScore = 0.82m,
                SustainabilityIndex = 0.75m,
                ImpactMultiplier = 2.3m,
                StakeholderSatisfaction = 4.1m
            };
        }

        private void StoreAnalyticsResult(string type, int entityId, object analytics)
        {
            // Store analytics results for later output
            // Implementation would depend on specific requirements
        }

        private void StoreComprehensiveResults(OrganizationalMetrics org, 
            FinancialPerformanceMetrics financial, VolunteerEngagementMetrics volunteer, 
            GrantEffectivenessMetrics grant)
        {
            // Store comprehensive analytics results
            // Implementation would depend on specific requirements
        }
        #endregion
    }

    #region Data Models
    public class DonorRecord
    {
        public int DonorID { get; set; }
        public string FirstName { get; set; }
        public string LastName { get; set; }
        public string OrganizationName { get; set; }
        public string Email { get; set; }
        public decimal TotalLifetimeDonations { get; set; }
        public DateTime? LastDonationDate { get; set; }
        public string DonationFrequency { get; set; }
    }

    public class ProgramRecord
    {
        public int ProgramID { get; set; }
        public string ProgramName { get; set; }
        public decimal Budget { get; set; }
        public decimal ActualSpent { get; set; }
        public int TargetBeneficiaries { get; set; }
        public int ActualBeneficiaries { get; set; }
        public DateTime? StartDate { get; set; }
        public DateTime? EndDate { get; set; }
    }

    public class DonorAnalytics
    {
        public int DonorID { get; set; }
        public DateTime AnalysisDate { get; set; }
        public string DonorSegment { get; set; }
        public decimal LifetimeValue { get; set; }
        public decimal ChurnRiskScore { get; set; }
        public decimal EngagementScore { get; set; }
        public decimal DonationFrequency { get; set; }
        public decimal PredictedNextDonation { get; set; }
    }

    public class ProgramImpactMetrics
    {
        public int ProgramID { get; set; }
        public DateTime MetricDate { get; set; }
        public decimal CostPerBeneficiary { get; set; }
        public decimal EfficiencyRatio { get; set; }
        public decimal OutcomeScore { get; set; }
        public decimal BudgetUtilization { get; set; }
        public string ImpactDescription { get; set; }
    }

    public class FinancialPerformanceMetrics
    {
        public DateTime MetricDate { get; set; }
        public decimal ProgramExpenseRatio { get; set; }
        public decimal FundraisingEfficiency { get; set; }
        public decimal AdministrativeRatio { get; set; }
    }

    public class VolunteerEngagementMetrics
    {
        public DateTime MetricDate { get; set; }
        public int ActiveVolunteers { get; set; }
        public decimal AverageHoursPerVolunteer { get; set; }
        public decimal RetentionRate { get; set; }
        public decimal EngagementScore { get; set; }
    }

    public class GrantEffectivenessMetrics
    {
        public DateTime MetricDate { get; set; }
        public decimal SuccessRate { get; set; }
        public decimal AverageGrantAmount { get; set; }
        public decimal ComplianceScore { get; set; }
        public decimal UtilizationRate { get; set; }
    }

    public class OrganizationalMetrics
    {
        public DateTime MetricDate { get; set; }
        public decimal OverallEfficiencyScore { get; set; }
        public decimal SustainabilityIndex { get; set; }
        public decimal ImpactMultiplier { get; set; }
        public decimal StakeholderSatisfaction { get; set; }
    }
    #endregion
}