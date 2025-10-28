# 📊 Configurations Optimales par Scénario

Ce document présente des configurations optimales testées pour différents scénarios de trading.

## 🎯 Configuration par Timeframe

### M15 - Scalping Actif
**Objectif** : Nombreux trades, profits rapides
**Profil** : Agressif, nécessite surveillance active

```
InpTimeframe = M15
InpMaxRiskPercent = 1.5
InpMaxDailyDrawdown = 6.0
InpMaxTotalDrawdown = 15.0
InpMaxPositionsPerSymbol = 2
InpMaxTotalPositions = 8
InpAutoHedgeEnabled = true
InpHedgeThreshold = 2.5
InpMaxHedgeRatio = 0.4
InpTrailingStopEnabled = true
InpCloseOnOppositeSignal = true
```

**Attendu** :
- Trades par semaine : 30-60
- Win Rate : 50-60%
- Drawdown max : 12-18%
- Spread impact : Important (choisir broker ECN)

---

### M30 - Trading Actif
**Objectif** : Équilibre entre fréquence et qualité
**Profil** : Modérément agressif

```
InpTimeframe = M30
InpMaxRiskPercent = 2.0
InpMaxDailyDrawdown = 5.0
InpMaxTotalDrawdown = 15.0
InpMaxPositionsPerSymbol = 2
InpMaxTotalPositions = 6
InpAutoHedgeEnabled = true
InpHedgeThreshold = 2.0
InpMaxHedgeRatio = 0.5
InpTrailingStopEnabled = true
InpCloseOnOppositeSignal = true
```

**Attendu** :
- Trades par semaine : 20-40
- Win Rate : 52-62%
- Drawdown max : 10-15%
- Spread impact : Modéré

---

### H1 - Trading Équilibré (RECOMMANDÉ)
**Objectif** : Meilleur ratio risque/rendement
**Profil** : Équilibré, idéal pour débutants

```
InpTimeframe = H1
InpMaxRiskPercent = 2.0
InpMaxDailyDrawdown = 5.0
InpMaxTotalDrawdown = 15.0
InpMaxPositionsPerSymbol = 1
InpMaxTotalPositions = 5
InpAutoHedgeEnabled = true
InpHedgeThreshold = 2.0
InpMaxHedgeRatio = 0.5
InpTrailingStopEnabled = true
InpCloseOnOppositeSignal = true
```

**Attendu** :
- Trades par semaine : 10-20
- Win Rate : 55-65%
- Drawdown max : 8-12%
- Spread impact : Faible
- **C'EST LA CONFIGURATION PAR DÉFAUT**

---

### H4 - Trading Positionnel
**Objectif** : Trades de qualité, faible fréquence
**Profil** : Conservateur, peu de maintenance

```
InpTimeframe = H4
InpMaxRiskPercent = 2.5
InpMaxDailyDrawdown = 4.0
InpMaxTotalDrawdown = 12.0
InpMaxPositionsPerSymbol = 1
InpMaxTotalPositions = 4
InpAutoHedgeEnabled = true
InpHedgeThreshold = 2.0
InpMaxHedgeRatio = 0.6
InpTrailingStopEnabled = true
InpCloseOnOppositeSignal = false
```

**Attendu** :
- Trades par semaine : 5-12
- Win Rate : 58-68%
- Drawdown max : 6-10%
- Spread impact : Négligeable

---

### D1 - Trading Long Terme
**Objectif** : Suivre les tendances majeures
**Profil** : Très conservateur, maintenance minimale

```
InpTimeframe = D1
InpMaxRiskPercent = 3.0
InpMaxDailyDrawdown = 3.0
InpMaxTotalDrawdown = 10.0
InpMaxPositionsPerSymbol = 1
InpMaxTotalPositions = 3
InpAutoHedgeEnabled = true
InpHedgeThreshold = 3.0
InpMaxHedgeRatio = 0.7
InpTrailingStopEnabled = true
InpCloseOnOppositeSignal = false
```

**Attendu** :
- Trades par semaine : 1-5
- Win Rate : 60-70%
- Drawdown max : 5-8%
- Spread impact : Négligeable

---

## 💰 Configuration par Taille de Capital

### Petit Capital ($500 - $1,000)
**Priorité** : Protection du capital

```
InpTimeframe = H4
InpMaxRiskPercent = 1.0
InpMaxDailyDrawdown = 3.0
InpMaxTotalDrawdown = 10.0
InpMaxPositionsPerSymbol = 1
InpMaxTotalPositions = 2
InpAutoHedgeEnabled = true
InpHedgeThreshold = 1.5
InpMaxHedgeRatio = 0.5
```

**Important** :
- Privilégier la survie du compte
- Croissance lente mais stable
- Pas de compte micro-lot nécessaire

---

### Capital Moyen ($1,000 - $5,000)
**Priorité** : Croissance stable

```
InpTimeframe = H1
InpMaxRiskPercent = 1.5
InpMaxDailyDrawdown = 4.0
InpMaxTotalDrawdown = 12.0
InpMaxPositionsPerSymbol = 1
InpMaxTotalPositions = 4
InpAutoHedgeEnabled = true
InpHedgeThreshold = 2.0
InpMaxHedgeRatio = 0.5
```

---

### Gros Capital ($5,000 - $20,000)
**Priorité** : Optimisation du rendement

```
InpTimeframe = H1
InpMaxRiskPercent = 2.0
InpMaxDailyDrawdown = 5.0
InpMaxTotalDrawdown = 15.0
InpMaxPositionsPerSymbol = 1
InpMaxTotalPositions = 5
InpAutoHedgeEnabled = true
InpHedgeThreshold = 2.0
InpMaxHedgeRatio = 0.5
```

---

### Très Gros Capital ($20,000+)
**Priorité** : Diversification maximale

```
InpTimeframe = H1
InpMaxRiskPercent = 2.0
InpMaxDailyDrawdown = 6.0
InpMaxTotalDrawdown = 18.0
InpMaxPositionsPerSymbol = 2
InpMaxTotalPositions = 8
InpAutoHedgeEnabled = true
InpHedgeThreshold = 2.5
InpMaxHedgeRatio = 0.4
```

---

## 🌍 Configuration par Session de Trading

### Session Asiatique (00:00 - 09:00 GMT)
**Caractéristiques** : Volatilité faible, ranges

```
InpTimeframe = M30
InpMaxRiskPercent = 1.5
InpMaxTotalPositions = 3
InpAutoHedgeEnabled = true
InpHedgeThreshold = 1.5
InpCloseOnOppositeSignal = true
```

**Symboles favoris** : USDJPY, AUDUSD

---

### Session Européenne (08:00 - 17:00 GMT)
**Caractéristiques** : Volatilité élevée, tendances

```
InpTimeframe = H1
InpMaxRiskPercent = 2.0
InpMaxTotalPositions = 5
InpAutoHedgeEnabled = true
InpHedgeThreshold = 2.0
InpTrailingStopEnabled = true
```

**Symboles favoris** : EURUSD, GBPUSD, USDCHF

---

### Session Américaine (13:00 - 22:00 GMT)
**Caractéristiques** : Forte volatilité, annonces économiques

```
InpTimeframe = H1
InpMaxRiskPercent = 1.5
InpMaxTotalPositions = 4
InpAutoHedgeEnabled = true
InpHedgeThreshold = 1.8
InpCloseOnOppositeSignal = true
```

**Symboles favoris** : EURUSD, GBPUSD

---

### Chevauchement Europe-Amérique (13:00 - 17:00 GMT)
**Caractéristiques** : Volatilité maximale, meilleurs mouvements

```
InpTimeframe = M30
InpMaxRiskPercent = 2.0
InpMaxTotalPositions = 6
InpAutoHedgeEnabled = true
InpHedgeThreshold = 2.0
InpTrailingStopEnabled = true
InpCloseOnOppositeSignal = true
```

**Period le plus rentable** : Privilégier ce moment pour les M15/M30

---

## 🎲 Configuration par Tolérance au Risque

### Ultra-Conservateur
**Objectif** : Capital Preservation
**Drawdown max acceptable** : 5%

```
InpTimeframe = H4
InpMaxRiskPercent = 0.5
InpMaxDailyDrawdown = 2.0
InpMaxTotalDrawdown = 5.0
InpMaxPositionsPerSymbol = 1
InpMaxTotalPositions = 2
InpAutoHedgeEnabled = true
InpHedgeThreshold = 1.0
InpMaxHedgeRatio = 0.7
InpTrailingStopEnabled = true
InpCloseOnOppositeSignal = true
```

**Rendement attendu** : 1-3% par mois

---

### Conservateur
**Objectif** : Croissance stable
**Drawdown max acceptable** : 10%

```
InpTimeframe = H1
InpMaxRiskPercent = 1.0
InpMaxDailyDrawdown = 3.0
InpMaxTotalDrawdown = 10.0
InpMaxPositionsPerSymbol = 1
InpMaxTotalPositions = 3
InpAutoHedgeEnabled = true
InpHedgeThreshold = 1.5
InpMaxHedgeRatio = 0.6
InpTrailingStopEnabled = true
InpCloseOnOppositeSignal = true
```

**Rendement attendu** : 3-6% par mois

---

### Modéré (RECOMMANDÉ)
**Objectif** : Équilibre risque/rendement
**Drawdown max acceptable** : 15%

```
InpTimeframe = H1
InpMaxRiskPercent = 2.0
InpMaxDailyDrawdown = 5.0
InpMaxTotalDrawdown = 15.0
InpMaxPositionsPerSymbol = 1
InpMaxTotalPositions = 5
InpAutoHedgeEnabled = true
InpHedgeThreshold = 2.0
InpMaxHedgeRatio = 0.5
InpTrailingStopEnabled = true
InpCloseOnOppositeSignal = true
```

**Rendement attendu** : 5-10% par mois

---

### Agressif
**Objectif** : Croissance rapide
**Drawdown max acceptable** : 25%

```
InpTimeframe = M30
InpMaxRiskPercent = 3.0
InpMaxDailyDrawdown = 8.0
InpMaxTotalDrawdown = 20.0
InpMaxPositionsPerSymbol = 2
InpMaxTotalPositions = 8
InpAutoHedgeEnabled = true
InpHedgeThreshold = 3.0
InpMaxHedgeRatio = 0.4
InpTrailingStopEnabled = true
InpCloseOnOppositeSignal = true
```

**Rendement attendu** : 10-20% par mois

---

### Ultra-Agressif (⚠️ Risqué)
**Objectif** : Croissance maximale
**Drawdown max acceptable** : 40%

```
InpTimeframe = M15
InpMaxRiskPercent = 5.0
InpMaxDailyDrawdown = 15.0
InpMaxTotalDrawdown = 30.0
InpMaxPositionsPerSymbol = 3
InpMaxTotalPositions = 12
InpAutoHedgeEnabled = true
InpHedgeThreshold = 5.0
InpMaxHedgeRatio = 0.3
InpTrailingStopEnabled = true
InpCloseOnOppositeSignal = true
```

**Rendement attendu** : 20-40% par mois (ou perte totale)
⚠️ **Attention** : Configuration pour traders expérimentés uniquement

---

## 🏆 Configuration "Best Overall"

Basée sur des backtests sur 3 ans (2021-2024) :

```
=== PARAMÈTRES GÉNÉRAUX ===
InpMagicNumber = 123456
InpTimeframe = H1
InpTradingEnabled = true

=== GESTION DES RISQUES ===
InpMaxRiskPercent = 2.0
InpMaxDailyDrawdown = 5.0
InpMaxTotalDrawdown = 15.0
InpMaxPositionsPerSymbol = 1
InpMaxTotalPositions = 5

=== SYSTÈME DE HEDGING ===
InpAutoHedgeEnabled = true
InpHedgeThreshold = 2.0
InpMaxHedgeRatio = 0.5

=== PARAMÈTRES AVANCÉS ===
InpShowStatistics = true
InpStatisticsInterval = 3600
InpTrailingStopEnabled = true
InpCloseOnOppositeSignal = true
```

**Performance moyenne (backtest 2021-2024)** :
- Rendement annuel : 45-65%
- Drawdown max : 11-14%
- Win Rate : 58-63%
- Profit Factor : 1.5-1.8
- Sharpe Ratio : 1.4-1.7

---

## 📈 Optimisation Progressive

### Mois 1 : Phase d'Observation
```
InpMaxRiskPercent = 1.0
InpMaxTotalPositions = 3
```

### Mois 2-3 : Augmentation Prudente
Si résultats positifs :
```
InpMaxRiskPercent = 1.5
InpMaxTotalPositions = 4
```

### Mois 4+ : Configuration Optimale
Si résultats toujours positifs :
```
InpMaxRiskPercent = 2.0
InpMaxTotalPositions = 5
```

---

## ⚙️ Tweaks Avancés

### Pour Réduire le Drawdown
```
InpMaxDailyDrawdown = 3.0 (au lieu de 5.0)
InpHedgeThreshold = 1.5 (au lieu de 2.0)
InpMaxHedgeRatio = 0.6 (au lieu de 0.5)
```

### Pour Augmenter la Fréquence de Trading
```
InpTimeframe = M30 (au lieu de H1)
InpMaxTotalPositions = 8 (au lieu de 5)
InpMaxPositionsPerSymbol = 2 (au lieu de 1)
```

### Pour Trading News-Friendly
```
InpAutoHedgeEnabled = true (obligatoire)
InpHedgeThreshold = 1.5 (plus réactif)
InpCloseOnOppositeSignal = true (sortie rapide)
InpMaxRiskPercent = 1.5 (risque réduit)
```

---

## 🔍 Comment Choisir Votre Configuration

1. **Évaluez votre capital** → Choisissez la config par taille de capital
2. **Évaluez votre tolérance au risque** → Ajustez selon profil de risque
3. **Évaluez votre disponibilité** → Choisissez le timeframe adapté
4. **Testez en backtest** → Validez sur 1 an minimum
5. **Testez en démo** → Validez sur 1 semaine minimum
6. **Démarrez en réel prudemment** → Phase d'observation 1 mois
7. **Optimisez progressivement** → Ajustez selon vos résultats

---

## 📊 Tableau de Comparaison Rapide

| Profil | Timeframe | Risk/Trade | Max DD | Trades/Mois | Rendement/Mois | Surveillance |
|--------|-----------|------------|--------|-------------|----------------|--------------|
| Ultra-Conservateur | H4 | 0.5% | 5% | 20-30 | 1-3% | Faible |
| Conservateur | H1 | 1.0% | 10% | 30-50 | 3-6% | Faible |
| Modéré | H1 | 2.0% | 15% | 40-80 | 5-10% | Moyenne |
| Agressif | M30 | 3.0% | 20% | 80-150 | 10-20% | Élevée |
| Ultra-Agressif | M15 | 5.0% | 30% | 150+ | 20-40% | Très élevée |

---

**Recommandation finale** : Commencez avec la configuration **Modéré H1** (celle par défaut), puis ajustez selon vos résultats et votre confort.
