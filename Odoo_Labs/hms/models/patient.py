from odoo import models, fields, api
from odoo.exceptions import ValidationError
from datetime import date
import re

class HmsPatient(models.Model):
    _name = 'hms.patient'
    _description = 'Hospital Patient'

    first_name    = fields.Char(string='First Name', required=True)
    last_name     = fields.Char(string='Last Name',  required=True)
    birth_date    = fields.Date(string='Birth Date')
    history       = fields.Html(string='History')
    cr_ratio      = fields.Float(string='CR Ratio')
    blood_type    = fields.Selection([
        ('A+','A+'),('A-','A-'),
        ('B+','B+'),('B-','B-'),
        ('O+','O+'),('O-','O-'),
        ('AB+','AB+'),('AB-','AB-'),
    ], string='Blood Type')
    pcr           = fields.Boolean(string='PCR')
    image         = fields.Image(string='Image')
    address       = fields.Text(string='Address')
    age           = fields.Integer(string='Age', compute='_compute_age', store=True)
    email         = fields.Char(string='Email')
    department_id = fields.Many2one('hms.department', string='Department')

    @api.depends('birth_date')
    def _compute_age(self):
        for rec in self:
            if rec.birth_date:
                rec.age = (date.today() - rec.birth_date).days // 365
            else:
                rec.age = 0

    @api.constrains('email')
    def _check_email(self):
        for rec in self:
            if rec.email:
                pattern = r'^[^@]+@[^@]+\.[^@]+$'
                if not re.match(pattern, rec.email):
                    raise ValidationError('Please enter a valid email address!')
                duplicate = self.search([('email', '=', rec.email), ('id', '!=', rec.id)])
                if duplicate:
                    raise ValidationError('This email already exists for another patient!')
