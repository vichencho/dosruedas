create index wksp_wsdosrm.idx_notif_tipo on
    wksp_wsdosrm.drm_tnotificacion (
        notif_tipo
    );


-- sqlcl_snapshot {"hash":"00331f6078d40f1a693fb7c9af0be4c3df679e3d","type":"INDEX","name":"IDX_NOTIF_TIPO","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>IDX_NOTIF_TIPO</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>DRM_TNOTIFICACION</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>NOTIF_TIPO</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}