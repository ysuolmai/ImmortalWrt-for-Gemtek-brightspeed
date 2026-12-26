#!/usr/bin/env node
'use strict';

const assert = require('node:assert/strict');
const fs = require('node:fs');

const source = fs.readFileSync(process.argv[2], 'utf8');
let modal;

function element(tag, attributes, children) {
	const options = attributes || {};
	return {
		tag,
		children,
		click: options.click,
		value: options.value == null ? (tag === 'textarea' ? children : '') : options.value,
		checked: options.checked != null
	};
}

const page = new Function('view', 'rpc', 'E', 'ui', '_', source)(
	{ extend: definition => definition },
	{ declare: () => () => {} },
	element,
	{ showModal: (_title, nodes) => { modal = nodes; }, hideModal: () => {} },
	text => text
);

function findSaveButton(nodes) {
	for (const node of nodes) {
		if (node.tag === 'button' && node.children === 'Save')
			return node;
		if (Array.isArray(node.children)) {
			const button = findSaveButton(node.children);
			if (button)
				return button;
		}
	}
}

// Keep the real editor's Save handler so the submitted address schema is tested.
function saveProvider(index) {
	page.openProvider(index);
	const button = findSaveButton(modal);
	assert.ok(button, 'provider Save button is present');
	button.click();
}

page.config = { DnsConf: [] };
page.renderProviders = () => {};
saveProvider(null);
const created = page.config.DnsConf[0];
assert.equal(Object.hasOwn(created.Ipv4, 'Ipv6Reg'), false);
assert.equal(created.Ipv6.Ipv6Reg, '');

created.Name = 'test-provider';
created.DNS.Secret = 'fixture-token';
created.Ipv4.Domains = ['router.example.test'];
created.Ipv6.Ipv6Reg = '^2400:';
saveProvider(0);
const edited = page.config.DnsConf[0];
assert.equal(Object.hasOwn(edited.Ipv4, 'Ipv6Reg'), false);
assert.equal(edited.Ipv6.Ipv6Reg, '^2400:');
assert.deepEqual(edited.Ipv4.Domains, ['router.example.test']);
assert.equal(edited.DNS.Secret, 'fixture-token');
console.log('DDNS-Go new and existing provider editor schemas passed');
