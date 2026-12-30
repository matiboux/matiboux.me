import type { Diff } from '~/i18n/types.d.ts'

import type { DefaultLocaleKeys } from './types.d.ts'

const locale = {
	// Global
	'Back to home page': 'Retour à la page d\'accueil',
	'and': 'et',
	// Footer
	'Open-source repository': 'Dépôt open-source',
	'Powered by': 'Propulsé par',
	'Made with love by': 'Fait avec amour par',
	// Legal
	'Legal': 'Mentions légales',
	'Responsible person': 'Responsable légal',
	'Owner, webmaster, data controller': 'Propriétaire, webmaster, responsable du traitement',
	'Hosting provider': 'Hébergeur',
	// Privacy
	'Privacy policy': 'Politique de confidentialité',
	'Privacy policy for our projects': 'Politique de confidentialité de nos projets',
	'Privacy policy for our projects with ads': 'Politique de confidentialité de nos projets avec publicité',
	'Personal data': 'Données personnelles',
	'Data controller': 'Responsable du traitement',
} as const

export default locale satisfies
	// Static type check for missing keys
	Readonly<Record<Diff<DefaultLocaleKeys, keyof typeof locale>, string>> &
	// Static type check for extra keys
	Readonly<Record<Diff<keyof typeof locale, DefaultLocaleKeys>, never>>
