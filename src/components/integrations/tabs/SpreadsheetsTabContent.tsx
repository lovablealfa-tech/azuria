
import { motion } from "framer-motion";
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card";
import { Badge } from "@/components/ui/badge";
import { FileSpreadsheet } from "lucide-react";
import SpreadsheetSync from "@/components/integrations/SpreadsheetSync";

const itemVariants = {
  hidden: { y: 20, opacity: 0 },
  visible: { y: 0, opacity: 1 }
};

export default function SpreadsheetsTabContent() {
  return (
    <motion.div variants={itemVariants}>
      <Card>
        <CardHeader>
          <div className="flex items-center justify-between">
            <CardTitle className="flex items-center gap-2">
              <FileSpreadsheet className="h-5 w-5" />
              Sincronização com Planilhas
            </CardTitle>
            <Badge variant="outline" className="bg-brand-50 text-brand-700">PRO</Badge>
          </div>
          <CardDescription>
            Mantenha suas planilhas do Google Sheets e Excel sempre atualizadas automaticamente
          </CardDescription>
        </CardHeader>
        <CardContent>
          <SpreadsheetSync />
        </CardContent>
      </Card>
    </motion.div>
  );
}
