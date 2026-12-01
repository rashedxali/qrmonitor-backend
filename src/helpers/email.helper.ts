import nodemailer from 'nodemailer';
import config from '../config';
import { logger } from './logger';

interface EmailOptions {
    email: string;
    subject: string;
    htmlContent: string;
}

interface Message {
    to: string;
    from: { name: string; email: string };
    subject: string;
    html: string;
}

interface Provider {
    name: string;
    send: (message: Message) => Promise<unknown>;
}

const smtpProvider = (name: string, host: string, user: string, pass: string): Provider => {
    const transport = nodemailer.createTransport({
        host,
        port: 587,
        requireTLS: true,
        auth: { user, pass },
        connectionTimeout: 10_000,
        greetingTimeout: 10_000,
        socketTimeout: 20_000,
    });

    return {
        name,
        send: ({ from, ...message }) =>
            transport.sendMail({ ...message, from: { name: from.name, address: from.email } }),
    };
};

// Providers in the order they are tried: SES, then Resend.
const buildProviders = (): Provider[] => {
    const {
        SES_SMTP_HOST,
        SES_SMTP_USER,
        SES_SMTP_PASSWORD,
        RESEND_API_KEY,
    } = process.env;
    const providers: Provider[] = [];

    if (SES_SMTP_USER && SES_SMTP_PASSWORD) {
        providers.push(
            smtpProvider(
                'SES',
                SES_SMTP_HOST || 'email-smtp.ap-southeast-1.amazonaws.com',
                SES_SMTP_USER,
                SES_SMTP_PASSWORD
            )
        );
    }
    if (RESEND_API_KEY) {
        providers.push(smtpProvider('Resend', 'smtp.resend.com', 'resend', RESEND_API_KEY));
    }

    return providers;
};

const providers = buildProviders();

export const sendEmail = async (options: EmailOptions) => {
    const message: Message = {
        to: options.email,
        from: {
            email: config.emailSender.email || 'no-reply@qrmonitor.app',
            name: config.emailSender.name || 'QR Monitor',
        },
        subject: options.subject,
        html: options.htmlContent,
    };

    let lastError: unknown = new Error('No email provider is configured');
    for (const provider of providers) {
        try {
            await provider.send(message);
            logger.info(`Email sent using ${provider.name}`);
            return { success: true };
        } catch (error: any) {
            logger.error(`Email via ${provider.name} failed: ${error.message}`);
            lastError = error;
        }
    }
    throw lastError;
};
