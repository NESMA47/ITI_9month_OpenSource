from odoo import models, fields, api
from odoo.exceptions import ValidationError, UserError

class ResPartner(models.Model):
    _inherit = 'res.partner'

    related_patient_id = fields.Many2one('hms.patient', string='Related Patient')
    vat = fields.Char(required=True)  # Tax ID mandatory

    @api.constrains('email', 'related_patient_id')
    def _check_email_not_in_patients(self):
        for rec in self:
            if rec.email:
                patient = self.env['hms.patient'].search([('email', '=', rec.email)])
                if patient:
                    raise ValidationError(
                        f'Email {rec.email} already exists in patient model!'
                    )

    def unlink(self):
        for rec in self:
            if rec.related_patient_id:
                raise UserError(
                    'You cannot delete a customer linked to a patient!'
                )
        return super().unlink()
