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
	'Legally responsible',
	'Owner, webmaster, data controller and DPO',
	'Hosting provider',
	// Privacy
	'Privacy policy',
	'Personal data',
] as const satisfies DefaultLocale

export type DefaultLocaleConst = typeof localeKeys
