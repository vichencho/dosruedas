create index wksp_wsdosrm.dmm_tordendetalle_tsede on
    wksp_wsdosrm.dmm_tordendetalle (
        ordendetalle_tsede
    );


-- sqlcl_snapshot {"hash":"04245d2f63111a2f82b50a1fd412c4514482f020","type":"INDEX","name":"DMM_TORDENDETALLE_TSEDE","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>DMM_TORDENDETALLE_TSEDE</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>DMM_TORDENDETALLE</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>ORDENDETALLE_TSEDE</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}