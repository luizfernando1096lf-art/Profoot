class_name GameEnums
extends RefCounted

enum PlayerPosition { Goalkeeper, Defender, Midfielder, Forward }
enum MatchResult { HomeWin, AwayWin, Draw }
enum TransferStatus { Proposed, Negotiating, Accepted, Rejected, Completed, Cancelled }
enum ContractType { Permanent, Loan, Youth }
enum SeasonPhase { PreSeason, InProgress, Finished }
enum CompetitionFormat { League, Cup, GroupStageKnockout, LeagueWithPlayoffs }
enum MatchStage { Group, RoundOf32, RoundOf16, QuarterFinal, SemiFinal, Final, RegularSeason }
enum FinanceType { TransferIncome, TransferExpense, Wages, PrizeMoney, TicketRevenue, Sponsorship, Merchandising, StadiumCosts, StaffSalary }
enum InjuryStatus { Fit, Minor, Moderate, Severe }
enum StaffRole { HeadCoach, AssistantCoach, Scout, Physio, FitnessCoach }
enum SeasonTarget { Campeao, Libertadores, Top4, TopMetade, MeioTabela, EvitarQueda, Sobrevivencia }
enum BoardPressure { Calmo, Preocupado, Perigo, Queimado, Demitido }
enum PersonalityType { Professional, Temperamental, Leader, Ambitious, Loyal, Mercenary, Perfectionist, Balanced }
enum PromiseType { WinTitle, QualifyContinental, AvoidRelegation, SignStarPlayer, PromoteYouth, ImproveFinances, WinDerby, ReachCupFinal, DevelopYoungsters, TopHalfFinish }
enum PromiseStatus { Active, Fulfilled, Broken, Expired }
enum GlobalEventCategory { EconomicCrisis, GoldenGeneration, MediaBoom, StadiumTragedy, CorruptionScandal, YouthRevolution, ForeignInvestment, WeatherDisruption, Pandemic, TechnologyBreakthrough }
enum NewsCategory { MatchReport, TransferRumor, BoardNews, AchievementSpotlight, GlobalEvent, PromiseUpdate, HallOfFame, SeasonPreview, DerbyPreview, InjuryReport, YouthSpotlight, ManagerSpeculation }
enum BroadcastTier { Nacional, Continental, Mundial }
enum AcademyLevel { Inexistente = 0, Basico = 1, Profissional = 2, Elite = 3, Mundial = 4 }
enum NamingRightsStatus { Disponivel, Negociando, Ativo, Expirado }
enum GameDifficulty { Easy, Medium, Advanced, Pro, Sandbox }
enum FanMood { Euforico, Feliz, Neutro, Insatisfeito, Revoltado }
enum MarketingCampaignType { RedesSociais, TVComercial, EventoEstadio, ProgramaComunitario, Local, Nacional, Internacional, SocioTorcedor }
enum ProductCategory { Camisa, Bandeira, Cachecol, Bone, Caneca, Outros }
enum SponsorCategory { Master, Uniforme, MaterialEsportivo, Regional }
enum SponsorSector { Technology, Automotive, FoodAndBeverage, Sports, Apparel, Finance, Energy, Telecom, Entertainment, Healthcare, Education, Logistics, Apostas }
enum SponsorNegotiationStatus { Pending, Countered, Accepted, Rejected }
enum SponsorContractStatus { Active, Expired, Terminated, Renegotiating }
enum SponsorEventType { NewOffer, ContractSigned, ContractExpired, ContractTerminated, PerformanceBonusPaid, AutoRenewed, ScandalPenalty, ClubPromoted, ClubRelegated }
enum RenewalDecision { Renew, Renegotiate, LetExpire }
enum MatchEventType { Goal, OwnGoal, MissedPenalty, YellowCard, SecondYellow, RedCard, Injury, Substitution, PenaltySaved, Woodwork }
