# Professional Multi-Symbol Expert Advisor v1.0

## 📋 Description

Expert Advisor (EA) sophistiqué pour MetaTrader 5 avec une architecture professionnelle multi-symboles. Cette EA implémente une stratégie complète et équilibrée avec des positions acheteuses ET vendeuses basées sur une analyse technique multi-timeframe avancée.

## ✨ Caractéristiques Principales

### 🎯 Stratégie de Trading Sophistiquée

- **Analyse technique multi-timeframe** : Combinaison de plusieurs timeframes pour une meilleure précision
- **Multiples indicateurs** : RSI, MACD, Bollinger Bands, ADX, Stochastique, EMA
- **Positions équilibrées** : Prend des positions acheteuses ET vendeuses selon les conditions du marché
- **Confirmation multi-indicateurs** : Minimum 5 confirmations avant d'ouvrir une position
- **Niveaux de force du signal** : WEAK, MEDIUM, STRONG (seuls MEDIUM et STRONG sont tradés)

### 📊 Trading Multi-Symboles

L'EA trade sur **5 symboles corrélés** pour diversifier le risque :

1. **EURUSD** (corrélation +0.85) - Euro vs Dollar US
2. **GBPUSD** (corrélation +0.75) - Livre Sterling vs Dollar US
3. **AUDUSD** (corrélation +0.70) - Dollar Australien vs Dollar US
4. **USDJPY** (corrélation -0.80) - Dollar US vs Yen Japonais
5. **USDCHF** (corrélation -0.85) - Dollar US vs Franc Suisse

Les corrélations sont utilisées pour le système de hedging protecteur.

### 🛡️ Gestion des Risques Avancée

- **Kelly Criterion** : Calcul optimal de la taille des positions
- **Money Management** : Risque maximum de 2% par trade (configurable)
- **Drawdown Protection** :
  - Limite journalière : 5% (configurable)
  - Limite totale : 15% (configurable)
- **Trailing Stop dynamique** : Basé sur l'ATR (Average True Range)
- **Stop Loss et Take Profit** : Calculés dynamiquement selon la volatilité
- **Contrôle de la volatilité** : Refuse les trades si la volatilité est inacceptable

### 🔐 Système de Hedging Protecteur

- **Hedging automatique** : Active automatiquement des positions protectrices
- **Seuil de protection** : Déclenché après 2% de perte (configurable)
- **Hedging corrélé** : Utilise des symboles inversement corrélés
- **Hedging direct** : Position opposée sur le même symbole si nécessaire
- **Gestion intelligente** : Ferme automatiquement les hedges quand la position principale redevient profitable

### 📈 Analyse Technique Complète

#### Timeframe Principal
- RSI (14) : Détection de surachat/survente
- MACD (12, 26, 9) : Identification de la tendance et des croisements
- Bollinger Bands (20, 2.0) : Identification des zones de prix extrêmes
- Stochastique (5, 3, 3) : Confirmation des signaux
- EMA (20, 50, 200) : Structure de la tendance
- ADX (14) : Force de la tendance
- ATR (14) : Mesure de la volatilité

#### Timeframe Supérieur (Confirmation)
- RSI : Confirmation de la direction
- EMA 50 : Confirmation de la tendance globale
- ADX : Confirmation de la force de la tendance

## 🔧 Installation

1. Copiez le dossier `Include` dans le répertoire `MQL5/Include` de MetaTrader 5
2. Copiez le fichier `ProfessionalMultiSymbolEA.mq5` dans `MQL5/Experts`
3. Compilez l'EA dans MetaEditor (F7)
4. Attachez l'EA à un graphique (n'importe quel symbole, mais de préférence EURUSD)

## ⚙️ Paramètres

### Paramètres Généraux

| Paramètre | Défaut | Description |
|-----------|--------|-------------|
| `InpMagicNumber` | 123456 | Numéro magique unique pour identifier les trades de cette EA |
| `InpTimeframe` | H1 | Timeframe principal de trading (M5, M15, H1, H4, D1) |
| `InpTradingEnabled` | true | Activer/désactiver le trading automatique |

### Gestion des Risques

| Paramètre | Défaut | Description |
|-----------|--------|-------------|
| `InpMaxRiskPercent` | 2.0 | Risque maximum par trade en % du capital |
| `InpMaxDailyDrawdown` | 5.0 | Drawdown journalier maximum en % |
| `InpMaxTotalDrawdown` | 15.0 | Drawdown total maximum en % |
| `InpMaxPositionsPerSymbol` | 1 | Nombre maximum de positions par symbole |
| `InpMaxTotalPositions` | 5 | Nombre maximum de positions simultanées |

### Système de Hedging

| Paramètre | Défaut | Description |
|-----------|--------|-------------|
| `InpAutoHedgeEnabled` | true | Activer le hedging automatique |
| `InpHedgeThreshold` | 2.0 | Seuil de perte (%) pour activer un hedge |
| `InpMaxHedgeRatio` | 0.5 | Ratio maximum de hedge (0.5 = 50% de la position) |

### Paramètres Avancés

| Paramètre | Défaut | Description |
|-----------|--------|-------------|
| `InpShowStatistics` | true | Afficher les statistiques dans le journal |
| `InpStatisticsInterval` | 3600 | Intervalle d'affichage des stats (secondes) |
| `InpTrailingStopEnabled` | true | Activer le trailing stop dynamique |
| `InpCloseOnOppositeSignal` | true | Fermer une position si signal opposé fort |

## 📖 Architecture du Code

### Structure Modulaire

```
ProfessionalMultiSymbolEA.mq5    (Fichier principal)
│
├── Include/
│   ├── TechnicalAnalysis.mqh    (Analyse technique multi-timeframe)
│   ├── RiskManager.mqh          (Gestion des risques et Kelly Criterion)
│   ├── SymbolManager.mqh        (Gestion multi-symboles et corrélations)
│   ├── HedgeManager.mqh         (Système de hedging protecteur)
│   └── SignalEngine.mqh         (Moteur de génération et exécution des signaux)
```

### Classes Principales

#### CTechnicalAnalysis
- Initialise et gère tous les indicateurs techniques
- Analyse la tendance du marché
- Génère des signaux de trading avec force et confiance
- Calcule dynamiquement SL et TP basés sur l'ATR

#### CRiskManager
- Implémente le Kelly Criterion pour le sizing optimal
- Contrôle les drawdowns journaliers et totaux
- Calcule les tailles de positions adaptées
- Gère le trailing stop dynamique
- Maintient des statistiques de performance

#### CSymbolManager
- Gère les 5 symboles corrélés
- Suit les performances par symbole
- Désactive temporairement un symbole après 3 pertes consécutives
- Contrôle l'exposition totale du portefeuille

#### CHedgeManager
- Détecte automatiquement les positions en perte
- Crée des hedges sur symboles corrélés ou en direct
- Ferme les hedges quand la position principale redevient profitable
- Gère les hedges de panier pour le portefeuille global

#### CSignalEngine
- Coordonne tous les modules
- Traite les signaux de tous les symboles
- Exécute les trades avec validation complète
- Gère les positions ouvertes (trailing, sorties anticipées)

## 🎯 Logique de Trading

### Génération des Signaux

Un signal d'**ACHAT** est généré quand :
- RSI < 30 et en train de remonter
- MACD croise au-dessus de sa ligne de signal
- Prix touche la bande de Bollinger inférieure
- Stochastique < 20 et croise vers le haut
- Prix au-dessus de l'EMA 50 du timeframe supérieur
- Tendance haussière confirmée (EMA20 > EMA50 > EMA200)
- **Minimum 5 confirmations requises**

Un signal de **VENTE** est généré quand :
- RSI > 70 et en train de baisser
- MACD croise en-dessous de sa ligne de signal
- Prix touche la bande de Bollinger supérieure
- Stochastique > 80 et croise vers le bas
- Prix en-dessous de l'EMA 50 du timeframe supérieur
- Tendance baissière confirmée (EMA20 < EMA50 < EMA200)
- **Minimum 5 confirmations requises**

### Force du Signal

- **WEAK** (1-4 confirmations) : Ignoré
- **MEDIUM** (5-6 confirmations) : Tradé avec prudence
- **STRONG** (7+ confirmations) : Tradé avec confiance maximale

### Protection des Positions

1. **Stop Loss dynamique** : 2.5x ATR
2. **Take Profit dynamique** : 3.5x ATR (ratio 1.4:1)
3. **Trailing Stop** : Active après 1.5x ATR de profit, suit à 2x ATR
4. **Hedging automatique** : Si perte > 2%
5. **Sortie anticipée** : Si signal opposé STRONG

## 📊 Statistiques et Monitoring

L'EA affiche périodiquement :

### Statistiques de Trading
- Nombre de signaux détectés
- Nombre de trades exécutés
- Taux d'exécution
- Positions ouvertes

### Statistiques de Risque
- Taux de réussite (Win Rate)
- Gain moyen / Perte moyenne
- Ratio risque/rendement
- Kelly Criterion actuel
- Drawdown journalier et total

### Statistiques de Hedging
- Nombre de hedges actifs
- Détails de chaque hedge
- Exposition nette du portefeuille

## ⚠️ Recommandations d'Utilisation

### Capital Minimum
- **Minimum recommandé** : $1,000 pour un compte standard
- **Optimal** : $5,000+ pour permettre une diversification efficace

### Type de Compte
- **Hedging activé** : Fortement recommandé
- **Levier** : 1:100 minimum, 1:500 optimal
- **Spread** : Compte ECN ou avec spreads réduits recommandé

### Timeframe
- **Recommandé pour débutants** : H1 ou H4
- **Traders expérimentés** : M15 ou M30
- **Éviter** : M1 ou M5 (trop de bruit, spreads élevés)

### Backtesting
1. Utilisez le **Strategy Tester** de MT5
2. Mode : **Every tick based on real ticks**
3. Période : Minimum 1 an
4. Symbole : EURUSD (l'EA gérera les autres automatiquement)
5. Balance initiale : $10,000 recommandé

### Optimisation
- Optimisez d'abord `InpMaxRiskPercent` (1.0 à 3.0)
- Puis `InpHedgeThreshold` (1.0 à 3.0)
- Testez différents timeframes
- **Ne pas sur-optimiser** : Risque d'overfitting

## 🚀 Avantages de cette EA

1. **Stratégie équilibrée** : Trade dans les deux directions (pas seulement vendeuse)
2. **Multi-symboles** : Diversification naturelle du risque
3. **Protection active** : Système de hedging automatique
4. **Gestion des risques rigoureuse** : Kelly Criterion + contrôle du drawdown
5. **Adaptation à la volatilité** : Calculs dynamiques basés sur l'ATR
6. **Code modulaire** : Facile à maintenir et à améliorer
7. **Statistiques complètes** : Monitoring transparent de la performance

## 🔍 Résolution des Problèmes

### L'EA n'ouvre aucune position
- Vérifiez que `InpTradingEnabled = true`
- Vérifiez que les symboles sont disponibles sur votre broker
- Consultez le journal pour voir si des signaux sont générés
- Vérifiez que vous n'avez pas atteint les limites de drawdown

### Erreur "Symbole non disponible"
- Ouvrez le Market Watch (Ctrl+M)
- Faites un clic droit > "Afficher tout"
- Vérifiez que EURUSD, GBPUSD, AUDUSD, USDJPY, USDCHF sont présents

### L'EA ouvre trop de positions
- Réduisez `InpMaxTotalPositions`
- Augmentez `InpMaxRiskPercent` (paradoxalement, cela réduit le nombre de positions car chacune est plus grande)
- Passez à un timeframe supérieur (H4 au lieu de H1)

### Pertes importantes
- Vérifiez votre `InpMaxRiskPercent` (ne dépassez pas 2%)
- Activez `InpAutoHedgeEnabled = true`
- Utilisez un timeframe plus élevé pour moins de trades
- Vérifiez les spreads de votre broker (doivent être compétitifs)

## 📝 Améliorations Futures Possibles

1. **Machine Learning** : Optimisation adaptative des paramètres
2. **News Filter** : Éviter de trader pendant les annonces économiques importantes
3. **Session Filter** : Trader uniquement pendant les sessions les plus actives
4. **Break-even automatique** : Déplacer le SL au prix d'entrée après X profit
5. **Partial Take Profit** : Fermer partiellement les positions à des niveaux prédéfinis
6. **Dashboard graphique** : Interface visuelle sur le graphique
7. **Alertes** : Notifications par email/push lors de l'ouverture de trades

## 📄 Licence

Copyright © 2025 Professional Trading Solutions

Cette EA est fournie "telle quelle" sans garantie d'aucune sorte. Le trading comporte des risques. Ne tradez qu'avec de l'argent que vous pouvez vous permettre de perdre.

## 🤝 Support

Pour toute question ou suggestion d'amélioration, consultez la documentation de MetaTrader 5 ou les forums de trading.

---

**AVERTISSEMENT** : Le trading sur le marché des changes comporte un niveau de risque élevé et peut ne pas convenir à tous les investisseurs. Avant de décider de trader, vous devez soigneusement considérer vos objectifs d'investissement, votre niveau d'expérience et votre tolérance au risque. Il existe une possibilité que vous subissiez une perte d'une partie ou de la totalité de votre investissement et, par conséquent, vous ne devez pas investir de l'argent que vous ne pouvez pas vous permettre de perdre.

**Performances passées ne garantissent pas les résultats futurs.**
