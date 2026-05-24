{
    'name': 'Hospital Management System',
    'version': '3.0',
    'category': 'Healthcare',
    'summary': 'Manage hospital patients',
    'depends': ['base', 'contacts'],
    'sequence': 1,
    'data': [
        'security/ir.model.access.csv',
        'views/department_views.xml',
        'views/doctors_views.xml',
        'views/patient_views.xml',
        'views/menus.xml',
        'views/res_partner_views.xml',
    ],
    'installable': True,
    'application': True,
}
