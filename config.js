'use strict';

// Public browser configuration. Authorization is enforced by Supabase RLS.
// If supabaseUrl changes, update the connect-src origin in index.html too.
window.SOMMA_CONFIG = Object.freeze({
  supabaseUrl: 'https://sxwsfgotsztetnawofyx.supabase.co',
  supabasePublishableKey: 'sb_publishable_-6YK_8hUcacGKNeVqc1Fvg_lP3oXd_g',
  siteUrl: 'https://sommaapp.github.io/',
  version: 'backend-v1',
  supabaseJsVersion: '2.118.0'
});
