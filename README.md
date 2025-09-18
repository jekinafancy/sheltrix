# Sheltrix - On-Chain Shelter Registry

A blockchain-based platform built on Stacks that connects displaced persons with safe shelter spaces through transparent, decentralized matching and resource coordination.

## 🏠 Project Overview

Sheltrix is an innovative humanitarian aid platform that leverages blockchain technology to create a transparent and efficient system for matching displaced persons with available shelter spaces. The system addresses critical challenges in emergency housing coordination by providing:

- **Real-time Shelter Availability**: Live updates on shelter capacity and resources
- **Secure Identity Management**: Privacy-preserving displaced person registration
- **Automated Matching**: Algorithm-based assignment of persons to appropriate shelters
- **Resource Tracking**: Transparent monitoring of shelter resources and aid distribution
- **Verification System**: Multi-stakeholder verification for shelter providers and aid organizations

## ✨ Key Features

### For Displaced Persons
- **Secure Registration**: Privacy-focused profile creation with essential information
- **Shelter Matching**: Automated matching based on needs, location, and availability
- **Status Tracking**: Real-time updates on shelter assignments and resources
- **Emergency Alerts**: Immediate notifications for available emergency spaces

### For Shelter Providers
- **Shelter Registration**: Easy onboarding for shelters, NGOs, and temporary housing providers
- **Capacity Management**: Real-time updates on bed availability and resources
- **Resource Allocation**: Track and manage aid distribution
- **Verification Badges**: Build trust through community and NGO verification

### For Aid Organizations
- **Oversight Dashboard**: Monitor shelter network and displaced person needs
- **Resource Coordination**: Efficiently distribute aid and resources
- **Impact Tracking**: Measure and report humanitarian impact
- **Emergency Response**: Rapid deployment of emergency shelter capacity

## 🏗️ Smart Contract Architecture

### `shelter-registry.clar`
Core shelter management contract featuring:
- Shelter registration and verification
- Capacity tracking and availability updates
- Resource inventory management
- Matching algorithm execution
- Emergency shelter activation

### `user-management.clar`
User and profile management system including:
- Displaced person registration
- Privacy-preserving profile management
- Need assessment and priority scoring
- Assignment tracking and history
- Emergency contact management

## 🎯 Use Cases

### Emergency Response
- **Natural Disasters**: Rapid shelter deployment during hurricanes, earthquakes, floods
- **Conflict Zones**: Safe space coordination for war-displaced populations
- **Mass Displacement**: Large-scale refugee camp management and coordination

### Ongoing Humanitarian Aid
- **Homeless Services**: Urban shelter network coordination
- **Transitional Housing**: Medium-term housing assistance programs
- **Migrant Support**: Border crossing and asylum seeker accommodation

### International Cooperation
- **NGO Coordination**: Multi-organization resource sharing
- **Government Integration**: Public sector emergency response systems
- **Cross-border Aid**: International refugee resettlement programs

## 🔒 Privacy & Security

- **Data Minimization**: Only collect essential information for matching
- **Encryption**: All personal data encrypted on-chain
- **Access Control**: Role-based permissions for different user types
- **Audit Trail**: Transparent logging of all system interactions
- **GDPR Compliance**: Right to erasure and data portability features

## 🚀 Getting Started

### Prerequisites
- [Clarinet](https://docs.hiro.so/clarinet) for Clarity development
- Node.js and npm for testing framework
- Stacks wallet for blockchain interaction

### Installation

1. Clone the repository:
   ```bash
   git clone <repository-url>
   cd sheltrix
   ```

2. Install dependencies:
   ```bash
   npm install
   ```

3. Run contract checks:
   ```bash
   clarinet check
   ```

4. Run tests:
   ```bash
   npm test
   ```

## 📊 Impact Metrics

The Sheltrix platform enables measurement of key humanitarian metrics:
- **Shelter Utilization Rate**: Percentage of available beds occupied
- **Average Placement Time**: Time from registration to shelter assignment
- **Resource Distribution Efficiency**: Aid delivery tracking and optimization
- **Network Coverage**: Geographic reach of shelter network
- **Success Rate**: Percentage of successful long-term placements

## 🔮 Future Enhancements

- **Mobile Application**: Native mobile apps for displaced persons and shelter managers
- **AI Matching**: Machine learning optimization for shelter assignments
- **Supply Chain Integration**: Direct coordination with humanitarian supply chains
- **Multi-chain Support**: Expansion to other blockchain networks
- **Offline Capability**: Emergency operation during network disruptions

## 🤝 Contributing

We welcome contributions from humanitarian organizations, developers, and policy makers:

1. Fork the repository
2. Create a feature branch
3. Make your changes with tests
4. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🔗 Links

- [Stacks Documentation](https://docs.stacks.co/)
- [Clarity Language Reference](https://docs.stacks.co/clarity/)
- [UN Refugee Agency (UNHCR)](https://www.unhcr.org/)
- [International Organization for Migration (IOM)](https://www.iom.int/)

---

**Built with ❤️ for humanitarian aid and displaced person support**
