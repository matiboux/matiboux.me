import type { DefaultLocale } from '~/i18n/types.d.ts'

export const localeKeys = [
	// Global
	'Back to home page',
	'and',
	// Footer
	'Open-source repository',
	'Powered by',
	'Made with love by',
	// Legal
	'Legal',
	'Responsible person',
	'Owner, webmaster, data controller',
	'Hosting provider',
	// Privacy
	'Privacy policy',
	'Privacy policy for our projects',
	'Privacy policy for our projects with ads',
	'Personal data',
	'Data controller',
] as const satisfies DefaultLocale

export type DefaultLocaleConst = typeof localeKeys
